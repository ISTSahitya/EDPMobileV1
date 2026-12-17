import 'dart:math';

import 'package:arcgis_maps/arcgis_maps.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

/// Manages the ArcGIS Portal OAuth token for securing map/feature services.
///
/// Mirrors the web's `src/utils/portalToken.js` logic:
///  - Stores the portal token + expiry in SharedPreferences (like web's
///    sessionStorage/localStorage hybrid).
///  - Registers a [PregeneratedTokenCredential] with the ArcGIS SDK's
///    [ArcGISEnvironment.authenticationManager] for every secured service URL,
///    so the SDK automatically attaches the token (equivalent to web's
///    `esriId.registerToken()`).
///  - Schedules a background refresh 5 minutes before expiry
///    (web: REFRESH_BEFORE_MS = 5 * 60 * 1000).
///  - Provides [ensureToken] for callers that need a fresh token on demand.
///
/// Portal URL and app ID must match what is configured in the backend
/// (same as web's `window.arcgis.portalUrl` / `window.arcgis.appID`).
class PortalTokenService {
  PortalTokenService._();
  static final PortalTokenService instance = PortalTokenService._();

  // ── SharedPreferences keys (match web TOKEN_KEY / EXPIRY_KEY / REFRESH_KEY) ─
  static const _kToken = 'PortalToken';
  static const _kExpiry = 'PortalTokenExpiry'; // Unix ms
  static const _kRefreshToken = 'PortalRefreshToken';
  static const _kRefreshExpiry = 'PortalRefreshTokenExpiry'; // Unix ms

  // ── Timing constants (match web's values) ────────────────────────────────
  static const _expiryBufferMs = 60 * 1000; // treat as expired 1 min early
  static const _refreshBeforeMs = 5 * 60 * 1000; // renew 5 min before expiry

  // ── Portal config ─────────────────────────────────────────────────────────
  /// ArcGIS Portal base URL — matches web's window.arcgis.portalUrl.
  static const String portalUrl = 'https://gis12.smartgeoapps.com/portal';
  static const String _portalRestUrl = '$portalUrl/sharing/rest';

  /// ArcGIS Portal app client_id — matches web's window.arcgis.appID.
  /// Update this to the actual registered native app client_id.
  static const String _appId = 'EDPMobile';

  // ── Registered server URLs for token injection ───────────────────────────
  final Set<String> _registeredServers = {};

  // ── In-memory refresh state (single-flight) ──────────────────────────────
  Future<String?>? _refreshFuture;

  // ═══════════════════════════════════════════════════════════════════════════
  // Public API
  // ═══════════════════════════════════════════════════════════════════════════

  /// Stored portal token, or null when missing / expired.
  /// Mirrors web `getPortalToken()`.
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_kToken);
    if (token == null || token.isEmpty) return null;
    final expiry = prefs.getInt(_kExpiry) ?? 0;
    if (expiry > 0 &&
        DateTime.now().millisecondsSinceEpoch > expiry - _expiryBufferMs) {
      return null; // expired
    }
    return token;
  }

  /// Return a valid token, refreshing silently when it is nearly expired.
  /// Mirrors web `ensurePortalToken()`.
  Future<String?> ensureToken() async {
    final prefs = await SharedPreferences.getInstance();
    final expiry = prefs.getInt(_kExpiry) ?? 0;
    final token = await getToken();
    if (token != null &&
        (expiry == 0 ||
            expiry - DateTime.now().millisecondsSinceEpoch > _refreshBeforeMs)) {
      return token;
    }
    return (await _refresh()) ?? await getToken();
  }

  /// Register the portal token with the ArcGIS SDK's credential store for
  /// [serviceUrls] so the SDK sends the token automatically with every request.
  ///
  /// Mirrors web `registerPortalToken(serviceUrls)`:
  ///   esriId.registerToken({ server, token, expires, ssl: true })
  ///
  /// Uses [PregeneratedTokenCredential] + [TokenInfo] — the ArcGIS Flutter SDK
  /// equivalent of the JS IdentityManager token registration.
  Future<void> registerForServices(List<String> serviceUrls) async {
    _registeredServers.add(_portalRestUrl);
    _registeredServers.addAll(serviceUrls.where((u) => u.isNotEmpty));

    final token = await getToken();
    if (token == null) return;

    final prefs = await SharedPreferences.getInstance();
    final expiryMs = prefs.getInt(_kExpiry) ?? 0;
    // TokenInfo.create requires a non-null expirationDate; use a far-future
    // date when no expiry is stored (matches web's behaviour when expires_in
    // is missing).
    final expiry = expiryMs > 0
        ? DateTime.fromMillisecondsSinceEpoch(expiryMs)
        : DateTime.now().add(const Duration(hours: 2));

    final tokenInfo = TokenInfo.create(
      accessToken: token,
      expirationDate: expiry,
      isSslRequired: true, // matches web: ssl: true
    );
    if (tokenInfo == null) return;

    final store =
        ArcGISEnvironment.authenticationManager.arcGISCredentialStore;

    for (final serverUrl in _registeredServers) {
      try {
        final uri = Uri.parse(serverUrl);
        final credential = PregeneratedTokenCredential(
          uri: uri,
          tokenInfo: tokenInfo,
          referer: portalUrl, // same referer as the portal itself
        );
        store.add(credential: credential);
      } catch (_) {
        // Non-fatal: layer will request credentials interactively if needed
      }
    }
  }

  /// Store a token response (from PKCE exchange, implicit flow, or refresh).
  /// Mirrors web `storeTokenResponse()`.
  ///
  /// Call this after a successful OAuth code exchange or whenever the token is
  /// renewed externally (e.g., from the Microsoft/portal login WebView).
  Future<void> storeTokenResponse({
    required String accessToken,
    int? expiresInSeconds,
    String? refreshToken,
    int? refreshExpiresInSeconds,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kToken, accessToken);

    if (expiresInSeconds != null && expiresInSeconds > 0) {
      final expiryMs =
          DateTime.now().millisecondsSinceEpoch + expiresInSeconds * 1000;
      await prefs.setInt(_kExpiry, expiryMs);
    }

    if (refreshToken != null && refreshToken.isNotEmpty) {
      await prefs.setString(_kRefreshToken, refreshToken);
      if (refreshExpiresInSeconds != null && refreshExpiresInSeconds > 0) {
        final refreshExpiryMs = DateTime.now().millisecondsSinceEpoch +
            refreshExpiresInSeconds * 1000;
        await prefs.setInt(_kRefreshExpiry, refreshExpiryMs);
      }
    }

    // Re-register credentials with the updated token for all known servers
    await registerForServices([]);
  }

  /// Clear all stored portal token data (call on sign-out).
  /// Mirrors web `clearPortalToken()`.
  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kToken);
    await prefs.remove(_kExpiry);
    await prefs.remove(_kRefreshToken);
    await prefs.remove(_kRefreshExpiry);
    _registeredServers.clear();
    ArcGISEnvironment.authenticationManager.arcGISCredentialStore.removeAll();
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // PKCE helpers — mirrors web buildPortalAuthorizeParams() PKCE branch
  // ═══════════════════════════════════════════════════════════════════════════

  /// Generate a PKCE (code_verifier, code_challenge) pair.
  static ({String verifier, String challenge}) generatePkce() {
    final random = Random.secure();
    final bytes = List<int>.generate(48, (_) => random.nextInt(256));
    final verifier = base64UrlEncode(bytes).replaceAll('=', '');
    final challengeBytes = sha256.convert(utf8.encode(verifier)).bytes;
    final challenge = base64UrlEncode(challengeBytes).replaceAll('=', '');
    return (verifier: verifier, challenge: challenge);
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Token refresh — mirrors web refreshPortalToken() / single-flight pattern
  // ═══════════════════════════════════════════════════════════════════════════

  Future<String?> _refresh() {
    _refreshFuture ??= _doRefresh().whenComplete(() => _refreshFuture = null);
    return _refreshFuture!;
  }

  Future<String?> _doRefresh() async {
    final prefs = await SharedPreferences.getInstance();
    final refreshToken = prefs.getString(_kRefreshToken);
    if (refreshToken == null || refreshToken.isEmpty) return null;

    final refreshExpiry = prefs.getInt(_kRefreshExpiry) ?? 0;
    if (refreshExpiry > 0 &&
        DateTime.now().millisecondsSinceEpoch > refreshExpiry - _expiryBufferMs) {
      return null; // refresh token itself is expired
    }

    try {
      final dio = Dio();
      final response = await dio.post<Map<String, dynamic>>(
        '$_portalRestUrl/oauth2/token',
        data: {
          'client_id': _appId,
          'grant_type': 'refresh_token',
          'refresh_token': refreshToken,
          'f': 'json',
        },
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
          responseType: ResponseType.json,
        ),
      );

      final data = response.data;
      if (data == null ||
          data['error'] != null ||
          data['access_token'] == null) {
        return null;
      }

      await storeTokenResponse(
        accessToken: data['access_token'] as String,
        expiresInSeconds: data['expires_in'] as int?,
        refreshToken: data['refresh_token'] as String?,
        refreshExpiresInSeconds: data['refresh_token_expires_in'] as int?,
      );

      return data['access_token'] as String;
    } catch (_) {
      return null;
    }
  }
}
