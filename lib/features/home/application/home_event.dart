part of 'home_bloc.dart';

abstract class HomeEvent {}

class UpdateEvent extends HomeEvent {}

class GetDirectionEvent extends HomeEvent {}

class GetLayersEvent extends HomeEvent {}

class GetBaseMapEvent extends HomeEvent {}

class ChooseFileEvent extends HomeEvent {}

class PickFileEvent extends HomeEvent {}

class StoreFileEvent extends HomeEvent {}

class RemoveFileEvent extends HomeEvent {}

class AddAttachmentEvent extends HomeEvent {
  final String url;
  // final File attachment;
  AddAttachmentEvent({
    required this.url,
  });
}

class AddPoiEvent extends HomeEvent {
  final Map data;
  final Map oldData;
  AddPoiEvent({required this.data, required this.oldData});
}

class RemoveBookmarkEvent extends HomeEvent {
  final List data;
  RemoveBookmarkEvent({required this.data});
}

class UpdateUserActivityEvent extends HomeEvent {
  final String activity;
  UpdateUserActivityEvent({required this.activity});
}

class ExportImageEvent extends HomeEvent {
  final String? name;
  final String? portrait;
  final String? format;
  final String type;
  ExportImageEvent({required this.type, this.portrait, this.format, this.name});
}

class UpdatePoiEvent extends HomeEvent {
  final Map data;
  final Map oldData;
  final BuildContext context;
  UpdatePoiEvent(
      {required this.data, required this.oldData, required this.context});
}

class ChooseClassificationEvent extends HomeEvent {}

class InsertPoiEvent extends HomeEvent {
  final Map data;
  final BuildContext? context;
  // final Map oldData;
  InsertPoiEvent({required this.data, required this.context});
}

class ChoosePoiTypeEvent extends HomeEvent {
  final int choosen;
  ChoosePoiTypeEvent({required this.choosen});
}

class ShowLoginEvent extends HomeEvent {}

class LoginUserEvent extends HomeEvent {
  final String username;
  final String password;

  LoginUserEvent({
    required this.username,
    required this.password,
  });
}

class ChangeBaseMapEvent extends HomeEvent {
  int choosenMap;
  ChangeBaseMapEvent({required this.choosenMap});
}

class GetBaseMapLayersEvent extends HomeEvent {
  String id;
  GetBaseMapLayersEvent({required this.id});
}

class ChangeMenuEvent extends HomeEvent {
  int? choosenMenu;
  ChangeMenuEvent({required this.choosenMenu});
}

class ChangePasswordEvent extends HomeEvent {
  final String oldPassword;
  final String email;
  final String newPassword;

  ChangePasswordEvent(
      {required this.oldPassword,
      required this.email,
      required this.newPassword});
}

class GetPOIEvent extends HomeEvent {
  final String id;
  GetPOIEvent({required this.id});
}

class GetSearchPOIEvent extends HomeEvent {
  final String offset;
  GetSearchPOIEvent({required this.offset});
}

class GetSearchAttachmentsEvent extends HomeEvent {
  final String url;
  GetSearchAttachmentsEvent({required this.url});
}

class GetBookmarksAttachmentsEvent extends HomeEvent {
  GetBookmarksAttachmentsEvent();
}

class DeleteBookmarksEvent extends HomeEvent {
  final Map body;
  DeleteBookmarksEvent({required this.body});
}

class GetPOIObject extends HomeEvent {
  final String id;
  GetPOIObject({required this.id});
}

class EditLayerListEvent extends HomeEvent {
  final int choosen;
  EditLayerListEvent({required this.choosen});
}
class RegisterUserEvent extends HomeEvent {
  final String username;
  final String firstName;
  final String password;
  final String email;
  final String phoneNumber;
  final String organization;
  final String country;
  final String role;
  final String lastName;

  RegisterUserEvent(
      {required this.username,
      required this.firstName,
      required this.password,
      required this.email,
      required this.phoneNumber,
      required this.organization,
      required this.country,
      required this.role,
      required this.lastName});
}

// class RegisterUserEvent extends HomeEvent {
//   final String username;
//   final String firstName;
//   final String password;
//   final String email;
//   final String phoneNumber;
//   final String organization;
//   final String jobTitle;
//   final String address;
//   final String city;
//   final String state;
//   final String postalCode;
//   final int status;
//   final int role;
//   final String lastName;

//   RegisterUserEvent(
//       {required this.username,
//       required this.firstName,
//       required this.password,
//       required this.email,
//       required this.phoneNumber,
//       required this.organization,
//       required this.status,
//       required this.role,
//       required this.lastName,
//       required this.jobTitle,
//       required this.address,
//       required this.city,
//       required this.state,
//       required this.postalCode,
//       });
// }

class LogoutEvent extends HomeEvent {}

class TogglePasswordVisibilityEvent extends HomeEvent {}

class ToggleRememberMeEvent extends HomeEvent {}

class ToggleConfirmPasswordVisibilityEvent extends HomeEvent {}

class ToggleNewPasswordVisibilityEvent extends HomeEvent {}

class UpdateSelectedItemEvent extends HomeEvent {
  final String selectedItem;
  UpdateSelectedItemEvent(this.selectedItem);
}

class ForgotPasswordScreenEvent extends HomeEvent {
  final String pageName;

  ForgotPasswordScreenEvent({required this.pageName});
}

class UserDataInitEvent extends HomeEvent {
  final UserDetails? userDetails;
  UserDataInitEvent({required this.userDetails});
}

class ChangeToEditPageEvent extends HomeEvent {
  final bool isEditable;
  ChangeToEditPageEvent({required this.isEditable});
}

class UserProfileUpdateEvent extends HomeEvent {
  final String username;
  final String email;
  final String phoneNumber;
  final String organization;
  final String country;
  final String currentEmail;
  final File profilePicture;

  UserProfileUpdateEvent({
    required this.username,
    required this.email,
    required this.phoneNumber,
    required this.organization,
    required this.country,
    required this.currentEmail,
    required this.profilePicture,
  });
}

class UserFeedbackEvent extends HomeEvent {
  final String username;
  final String email;
  final String feedBackStatus;
  final String feedBackInstruction;

  UserFeedbackEvent(
      {required this.username,
      required this.email,
      required this.feedBackStatus,
      required this.feedBackInstruction});
}

class CoordinateOnTapEvent extends HomeEvent {
  final int selectedIndex;
  CoordinateOnTapEvent({required this.selectedIndex});
}

class ChooseLayerForPOI extends HomeEvent {
  final int selectedIndex;
  ChooseLayerForPOI({required this.selectedIndex});
}

class PickMediaEvent extends HomeEvent {
  final ImageSource source;
  PickMediaEvent({required this.source});
}

class ProfileEditMediaEvent extends HomeEvent {
  final ImageSource source;
  ProfileEditMediaEvent({required this.source});
}

class ToggleLayerVisibilityEvent extends HomeEvent {}

class SelectLayerItemEvent extends HomeEvent {
  final int selectedIndex;
  SelectLayerItemEvent({required this.selectedIndex});
}

class PickMediaEditEvent extends HomeEvent {
  final ImageSource source;
  PickMediaEditEvent({required this.source});
}

class PickMultipleVideosEvent extends HomeEvent {
  final ImageSource source;
  PickMultipleVideosEvent(this.source);
}

class AddNewVideoEvent extends HomeEvent {
  final String newVideoPath;
  AddNewVideoEvent({required this.newVideoPath});
}

class ReplaceVideoEvent extends HomeEvent {
  final int index;
  final String newVideoPath;
  ReplaceVideoEvent({required this.index, required this.newVideoPath});
}

class AddNewAudioEvent extends HomeEvent {
  final String newAudioPath;
  AddNewAudioEvent({required this.newAudioPath});
}

class EmailChangedEvent extends HomeEvent {
  final String email;
  EmailChangedEvent(this.email);
}

class ItemTappedEvent extends HomeEvent {
  final String selectedItem;

  ItemTappedEvent(this.selectedItem);
}

class LeaderboardEvent extends HomeEvent {}

class ContributionEvent extends HomeEvent {}

class GeneralInfoEvent extends HomeEvent {}

class BookmarksPostEvent extends HomeEvent {
  final int id;
  final String userName;
  final String email;
  final String title;
  final int objectId;
  final String layerName;
  final bool isBookarked;

  BookmarksPostEvent({
    required this.email,
    required this.id,
    required this.userName,
    required this.title,
    required this.objectId,
    required this.layerName,
    required this.isBookarked,
  });
}

class BookmarksGetEvent extends HomeEvent {}
