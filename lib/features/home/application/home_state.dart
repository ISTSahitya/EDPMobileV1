part of 'home_bloc.dart';

abstract class HomeState {}

final class HomeInitialState extends HomeState {}

final class HomeLoadingStartState extends HomeState {}

final class HomeLoadingStopState extends HomeState {}

final class LogoutState extends HomeState {}

final class DataUpdateState extends HomeState {}

final class ChooseClassificationState extends HomeState {}

final class POISuccessState extends HomeState {}

final class HomeUpdateState extends HomeState {}

final class ShowLoginState extends HomeState {}

final class GetPOITpyeState extends HomeState {}

final class LoginLoadingState extends HomeState {}

final class LoginSuccessState extends HomeState {}

final class LoginFailureState extends HomeState {
  String message;
  LoginFailureState({required this.message});
}

class LoginUpdateState extends HomeState {
  final bool showPassword;
  final bool isChecked;
  final bool showConfirmPassword;
  final bool showNewPassword;

  LoginUpdateState(
      {required this.showPassword,
      required this.isChecked,
      required this.showConfirmPassword,
      required this.showNewPassword});
}

class UpdateSelectedItemState extends HomeState {
  final String selectedItem;

  UpdateSelectedItemState(this.selectedItem);
}

class ForgotPasswordScreenState extends HomeState {
  final String pageName;

  ForgotPasswordScreenState({required this.pageName});
}

class ChangeToEditPageState extends HomeState {
  final bool isEditable;
  ChangeToEditPageState({required this.isEditable});
}

class ChangePasswordLoadingState extends HomeState {}

class ChangePasswordSuccessState extends HomeState {}

class ChangePasswordFailedState extends HomeState {
  String message;
  ChangePasswordFailedState({required this.message});
}

class UserProfileUpdateState extends HomeEvent {
  final String username;
  final String email;
  final String phoneNumber;
  final String organization;
  final String country;
  final String currentEmail;

  UserProfileUpdateState({
    required this.username,
    required this.email,
    required this.phoneNumber,
    required this.organization,
    required this.country,
    required this.currentEmail,
  });
}

class ProfileUpdateLoadingState extends HomeState {}

class ProfileUpdateSuccessState extends HomeState {}

class ProfileUpdateFailedState extends HomeState {
  String message;
  ProfileUpdateFailedState({required this.message});
}

final class FeedBackSuccessState extends HomeState {}

class CoordinateOnTapState extends HomeState {
  final int selectedIndex;
  CoordinateOnTapState({required this.selectedIndex});
}

class LayerVisibilityToggledState extends HomeState {
  final bool isLayerExpanded;

  LayerVisibilityToggledState({required this.isLayerExpanded});
}

class LayerItemSelectedState extends HomeState {
  final int selectedLayer;
  final bool isLayerExpanded;

  LayerItemSelectedState(
      {required this.selectedLayer, required this.isLayerExpanded});
}

class VideosUpdateState extends HomeState {
  final List<String> videoThumbnails;
  VideosUpdateState({required this.videoThumbnails});
}

class AudioUpdateState extends HomeState {}

class EmailFieldState extends HomeState {
  final bool isEmailEmpty;
  final bool isInitial;

  EmailFieldState({required this.isEmailEmpty, this.isInitial = true});
}

class TappedItemLoadingState extends HomeState {}

class TappedItemLoadedState extends HomeState {}

class LeaderboardLoadingState extends HomeState {}

class LeaderboardStopState extends HomeState {}

class ContributionLoadingState extends HomeState {}

class ContributionStopState extends HomeState {}

class BookmarksPostState extends HomeState {
  final bool isBookmarked;

  BookmarksPostState({
    required this.isBookmarked,
  });
}

// class BookmarksGetState extends HomeState {
//   final List<BookmarksData> bookmarksData;
//   BookmarksGetState({
//     required this.bookmarksData,
//   });
// }

class BookmarksLoadingState extends HomeState {}

class BookmarksStopState extends HomeState {}

class GeneralInfoLoadingState extends HomeState {}

class GeneralInfoStopState extends HomeState {}
