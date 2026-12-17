import 'package:flutter/foundation.dart';
import 'package:video_player/video_player.dart';

class VideoService {
  VideoService._();
  static final VideoService instance = VideoService._();

  VideoPlayerController? controller;

  Future<void> initialize() async {
    if (controller != null) return;
    controller = VideoPlayerController.asset("assets/video/EDP_video.mp4");
    controller!.initialize().then((_) {
      controller!
        ..setVolume(0.0)
        ..setLooping(true)
        ..play();
    }).catchError((e) {
      debugPrint('VideoService init error: $e');
      controller?.dispose();
      controller = null;
    });
  }

  void dispose() {
    controller?.dispose();
    controller = null;
  }
}
