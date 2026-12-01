import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:edpapp/core/model/user_detail_model.dart';
import 'package:edpapp/core/utils/custom_snack_bar.dart';
import 'package:edpapp/di/locator.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:media_store_plus/media_store_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:screenshot/screenshot.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../../common/common.dart';
import 'package:video_player/video_player.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
// import 'package:pdf/widgets.dart ' as pw;

part 'home_event.dart';

part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  String textDirection = 'ltr';
  final scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final GlobalKey<FormState> formKeySignup = GlobalKey<FormState>();
  TextEditingController searchText = TextEditingController();
  TextEditingController textController = TextEditingController();
  TextEditingController usernameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();
  TextEditingController newPasswordController = TextEditingController();


  TextEditingController rUsernameController = TextEditingController();
  TextEditingController rPasswordController = TextEditingController();
  TextEditingController rFirstNameController = TextEditingController();
  TextEditingController rLastNameController = TextEditingController();
  TextEditingController rEmailController = TextEditingController();
  TextEditingController rPhonenumberController = TextEditingController();
  TextEditingController rOrganizationController = TextEditingController();
  TextEditingController rCountryController = TextEditingController();
  TextEditingController rRoleController = TextEditingController();
  TextEditingController fEmailController = TextEditingController();
  // TextEditingController rUsernameController = TextEditingController();
  // TextEditingController rPasswordController = TextEditingController();
  // TextEditingController rFirstNameController = TextEditingController();
  // TextEditingController rLastNameController = TextEditingController();
  // TextEditingController rEmailController = TextEditingController();
  // TextEditingController rPhonenumberController = TextEditingController();
  // TextEditingController rOrganizationController = TextEditingController();
  // TextEditingController rCountryController = TextEditingController();
  // TextEditingController rRoleController = TextEditingController();
  // TextEditingController fEmailController = TextEditingController();
  // TextEditingController jobTitleController = TextEditingController();
  // TextEditingController addressController = TextEditingController();
  // TextEditingController cityController = TextEditingController();
  // TextEditingController stateController = TextEditingController();
  // TextEditingController postalCodeController = TextEditingController();
  // // TextEditingController cityController = TextEditingController();

  TextEditingController pNameController = TextEditingController();
  TextEditingController pClassController = TextEditingController();
  TextEditingController pClassDController = TextEditingController();
  TextEditingController pCommentController = TextEditingController();
  TextEditingController pDescriptionController = TextEditingController();
  TextEditingController pStoriesController = TextEditingController();
  TextEditingController pStatusController = TextEditingController();
  TextEditingController pOrganizationController = TextEditingController();
  TextEditingController pClassificationController = TextEditingController();
  TextEditingController pMunicipilatyController = TextEditingController();
  TextEditingController pEmiratesController = TextEditingController();
  TextEditingController pPoemController = TextEditingController();
  TextEditingController pCityController = TextEditingController();
  TextEditingController pointXController = TextEditingController();
  TextEditingController pointYController = TextEditingController();
  TextEditingController pointX1Controller = TextEditingController();
  TextEditingController pointX2Controller = TextEditingController();
  TextEditingController pointX3Controller = TextEditingController();
  TextEditingController pointY1Controller = TextEditingController();
  TextEditingController pointY2Controller = TextEditingController();
  TextEditingController pointY3Controller = TextEditingController();

  TextEditingController feedbackNameController = TextEditingController();
  TextEditingController feedbackEmailController = TextEditingController();
  TextEditingController feedbackDescriptionController = TextEditingController();

  TextEditingController printTilteController = TextEditingController();
  TextEditingController printFormatController = TextEditingController();

  LatLng currentLatLng = const LatLng(11.0696161, 76.999307);

  // LoginResponseData? userLoginData;
  // LoginResponseModel? loginResponseModel;
  VideoPlayerController? videoPlayerController;
  AudioPlayer? player;
  // UserDetails? userData;
  ScreenshotController scController = ScreenshotController();

  String? selectedCategory;
  String selectedLanguage = 'en';
  String selectedFeedbackStatus = '';
  bool showPassword = false;
  bool searchEnable = false;
  bool isChecked = false;
  bool isDarkTheme = false;
  bool showPrintExportOption = false;
  bool showExportOption = false;
  bool showPrintOption = false;
  bool showSearchWidget = true;
  bool manageBookmarks = false;
  bool? isBookmarked;
  bool? isFormValid;
  bool? isHighLighted;
  String? highlightedItem;
  String? mediaImage;
  String? profileEditImage;
  String? uploadEditPhotos;
  ImagePicker picker = ImagePicker();
  List<String> mediaVideos = [];
  List<String> mediaAudios = [];
  List<int> objectIdList = [];
  // List<BookmarksDatas> bookmarksList = [];
  List bookMarkRemove = [];
  // List<LeaderboardModel> leaderBoardList = [];
  int selectedCoordinate = 1;
  int selectedLayerForPOI = 0;
  List feedBack = [
    // AppImages.feedbackGood,
    // AppImages.feedbackExcellent,
    // AppImages.feedbackAverage,
    // AppImages.feedbackPoor,
    // AppImages.feedbackBad,
  ];

  List feedBackColors = [
    Color(0x2885FC9B),
    Color(0x2881EEFF),
    Color(0x28FAEE7E),
    Color(0x28FBA356),
    Color(0xFFFE9494),
  ];
  int? selectedFeedbackIndex;
  int? menu;
  int? choosenPoiType;

  int choosenMap = 0;

  List bookMarkList = [
    // {
    //   "name": "Maskar Al Hidaybah",
    //   "images": AppImages.bookmarksUI,
    // },
    // {
    //   "name": "Al 'Imayrah",
    //   "images": AppImages.bookmarksUI,
    // },
    // {
    //   "name": "Sat-h Al Bateel",
    //   "images": AppImages.bookmarksUI,
    // },
    // {
    //   "name": "Jazeerat Um Al Nar",
    //   "images": AppImages.bookmarksUI,
    // }
  ];

  List baseMapList = [];
  List baseMapLayers = [];

  // List<FeaturesListData> features = [];
  List featureObject = [];
  List featureServices = [];
  bool isLoading = false;
  bool showConfirmPassword = false;
  bool showNewPassword = false;
  bool isEditable = false;
  bool? loginStatus;
  bool isLayerExpanded = false;
  int? selectedLayer;
  String? choosenObject;
  int? choosenClassification;

  String selectedItem = 'UAE';
  String selectOrganization = 'DMT';
  String selectClass = "Zubara";
  String selectedStatus = "Needs Review";
  String selectedClassification = "Marine";
  String selectedMunicipilaty = "AAM";
  String pageName = "Signin";
  String selectedSearch = "";
  String selectLayout = 'A4 Portrait';

  List layersList = [];
  // List<GeneralInfoData> generalInfoData = [];

  Map? addingCoordinates;

  List<String> categoryList = [
    "Tawi",
    "Island",
    "Maskar",
    "Bad",
    "Ghalil",
    "Burqa",
    "Niqa",
    "Island",
    "Seh",
    "Ramla",
    "Irq",
    "Halat",
    "Sabkha",
    "Qarn",
    "Ghaf",
    "Khor",
    "Mahdar",
    "wadi",
    "Forest",
    "Dugha",
    "Khourat"
  ];

  bool chooseFile = false;

  // List<ContributionData> contributionList = [];

  // List<UserDataLeaderBoard>? leaderBoardList;

  HomeBloc() : super(HomeInitialState()) {
    // update
    on<UpdateEvent>((event, emit) => emit(HomeUpdateState()));
    on<GetDirectionEvent>(getDirection);
    on<ToggleConfirmPasswordVisibilityEvent>(
        _onToggleConfirmPasswordVisibility);
    on<TogglePasswordVisibilityEvent>(_onTogglePasswordVisibility);
    on<ToggleNewPasswordVisibilityEvent>(_onToggleNewPasswordVisibility);
    on<ToggleRememberMeEvent>(_onToggleRememberMe);
    on<UpdateSelectedItemEvent>(updateSelectedItemDropdown);
    on<ForgotPasswordScreenEvent>(changeToForgotPageOne);
    on<LogoutEvent>(logout);
    on<UserDataInitEvent>(userDataInit);
    on<ChangeToEditPageEvent>(changeToEditPage);
    on<ChangeBaseMapEvent>(changeBaseMap);
    on<ChangeMenuEvent>(changeMenu);
    on<CoordinateOnTapEvent>(selectedCoordinateFunction);
    on<ChooseLayerForPOI>(chooseLayerPoiFunc);
    on<PickMediaEvent>(addMediaImage);
    on<ProfileEditMediaEvent>(editProfileImage);
    on<EditLayerListEvent>(editLayers);
    on<GetLayersEvent>(getLayers);
    on<ToggleLayerVisibilityEvent>(_onToggleLayerVisibility);
    on<SelectLayerItemEvent>(_onSelectLayerItem);
    on<PickMediaEditEvent>(editMediaImage);
    on<PickMultipleVideosEvent>(addMediaVideos);
    on<ReplaceVideoEvent>(onReplaceVideo);
    on<AddNewVideoEvent>(onAddNewVideo);
    on<AddNewAudioEvent>(onAddNewAudio);
    on<ShowLoginEvent>(showLoginPopup);
    on<ChooseFileEvent>(chooseFileFunc);
    on<PickFileEvent>(pickFileFunc);
    on<RemoveFileEvent>(removeFileFunc);
    on<StoreFileEvent>(storeAttachment);
    // on<InsertPoiEvent>(insertPoi);
    on<ChooseClassificationEvent>(chooseClassificationFunc);
    on<ExportImageEvent>(exportImage);
    on<ItemTappedEvent>(onItemTappedEvent);
  }

  void changeBaseMap(ChangeBaseMapEvent event, Emitter<HomeState> emit) async {
    choosenMap = event.choosenMap;
    add(GetBaseMapLayersEvent(id: baseMapList[event.choosenMap]['id']));
    emit(DataUpdateState());
  }

  void exportImage(ExportImageEvent event, Emitter<HomeState> emit) async {
    print('started');
    var dic = await getExternalStorageDirectories();
    print(dic.toString());
// await Permission.storage.request();
// if(await Permission.storage.request().isGranted){
    final directory =
        (await getExternalStorageDirectory())!.path; //from path_provide package
    String fileName = 'map_view_${DateTime.now()}.${event.type}';
    var path = directory;
    final mediaStorePlugin = MediaStore();
    if (event.type == 'pdf') {
      print('data is ${event.format} ${event.portrait}');
      fileName = '${event.name}.${event.type}';
      scController.capture().then((v) async {
        print(v.toString());
        pw.Document pdf = pw.Document();
        pdf.addPage(
          pw.Page(
            pageFormat:
                (event.format == 'A3') ? PdfPageFormat.a3 : PdfPageFormat.a4,
            orientation:
                (event.portrait.toString().toLowerCase() == 'landscape')
                    ? pw.PageOrientation.landscape
                    : pw.PageOrientation.portrait,
            build: (context) {
              return pw.Expanded(
                  fit: pw.FlexFit.tight,
                  child: pw.Image(pw.MemoryImage(v!), fit: pw.BoxFit.contain));
            },
          ),
        );
        File pdfFile = File('$directory/$fileName');
        pdfFile.writeAsBytesSync(await pdf.save());
        await Printing.layoutPdf(
            onLayout: (PdfPageFormat format) async => pdf.save());

        //  await MediaStore.ensureInitialized();
        // MediaStore.appFolder = 'AlDaleela';
        // // mediaStorePlugin.requestForAccess(initialRelativePath: directory);
        // await mediaStorePlugin.saveFile(tempFilePath:'$directory/$fileName' , dirType: DirType.download, dirName: DirName.download,);
        // print(onValue.toString());
      });
      // showToast(message: 'File downloaded successfully');
    } else {
      scController
          .captureAndSave(path, fileName: fileName)
          .then((onValue) async {
//  await FileSaver.instance.saveFile(filePath:onValue! , name: 'test.png');
        await MediaStore.ensureInitialized();
        MediaStore.appFolder = 'AlDaleela';
        // mediaStorePlugin.requestForAccess(initialRelativePath: directory);
        await mediaStorePlugin.saveFile(
            tempFilePath: onValue!,
            dirType: DirType.download,
            dirName: DirName.download);
        print(onValue.toString());

        showToast(message: 'File downloaded successfully');
      });
    }

//  showPrintOption = false;
    showExportOption = false;
    emit(DataUpdateState());
// }else{
//   print('no permission');
// }
// print('completed $path');
  }

  void chooseFileFunc(ChooseFileEvent event, Emitter<HomeState> emit) async {
    pickedFile = null;
    fileName = '';
    currentChoosenFile.clear();
    if (chooseFile) {
      chooseFile = false;
    } else {
      chooseFile = true;
    }
    // add(GetBaseMapLayersEvent(id: baseMapList[event.choosenMap]['id']));
    emit(DataUpdateState());
  }

  void removeFileFunc(RemoveFileEvent event, Emitter<HomeState> emit) async {
    pickedFile = null;
    fileName = '';

    // add(GetBaseMapLayersEvent(id: baseMapList[event.choosenMap]['id']));
    emit(DataUpdateState());
  }

  void showLoginPopup(ShowLoginEvent event, Emitter<HomeState> emit) async {
    print('coming here perfectly');
    // Navigator.pop(event.context);
    emit(ShowLoginState());
  }

  void changeMenu(ChangeMenuEvent event, Emitter<HomeState> emit) async {
    menu = (event.choosenMenu != null) ? event.choosenMenu : null;
    addingCoordinates = null;
    isAdd = false;
    choosenClassification = null;
    currentChoosenFile.clear();
    if (event.choosenMenu == 4) {
      showPrintExportOption = true;
    } else {
      showPrintExportOption = false;
    }
    emit(DataUpdateState());
  }

  void choosePoiType(ChoosePoiTypeEvent event, Emitter<HomeState> emit) async {
    choosenPoiType = event.choosen;
    add(ChangeMenuEvent(choosenMenu: 3));
    emit(DataUpdateState());
  }

  void _onToggleLayerVisibility(
      ToggleLayerVisibilityEvent event, Emitter<HomeState> emit) {
    isLayerExpanded = !isLayerExpanded;
    emit(LayerVisibilityToggledState(isLayerExpanded: isLayerExpanded));
  }

  void _onSelectLayerItem(SelectLayerItemEvent event, Emitter<HomeState> emit) {
    selectedLayer = event.selectedIndex;
    isLayerExpanded = false; // Collapse dropdown after selection
    emit(LayerItemSelectedState(
      selectedLayer: selectedLayer!,
      isLayerExpanded: isLayerExpanded,
    ));
  }

  void updateSelectedItemDropdown(
      UpdateSelectedItemEvent event, Emitter<HomeState> emit) async {
    selectLayout = event.selectedItem;
    emit(
      UpdateSelectedItemState(event.selectedItem),
    );
  }

  void editLayers(EditLayerListEvent event, Emitter<HomeState> emit) async {
    if (layersList[event.choosen]['show'] == true) {
      layersList[event.choosen]['show'] = false;
    } else {
      layersList[event.choosen]['show'] = true;
    }
    add(GetDirectionEvent());
    emit(
      DataUpdateState(),
    );
  }

  void changeToForgotPageOne(
      ForgotPasswordScreenEvent event, Emitter<HomeState> emit) async {
    pageName = event.pageName;
    emit(
      ForgotPasswordScreenState(pageName: pageName),
    );
  }

  void logout(LogoutEvent event, Emitter<HomeState> emit) async {
    userData = null;
    await AppSharedPreference.setUserId('');
    await AppSharedPreference.setUserDetails('');
    await AppSharedPreference.setLoginStatus(false);
    add(UpdateUserActivityEvent(activity: 'Logged out'));
    emit(
      LogoutState(),
    );
  }

  WebViewController? webController;

  String jsString =
      'document.addEventListener("contextmenu", event => event.preventDefault());';

Future<void> getDirection(HomeEvent event, Emitter<HomeState> emit) async {
  emit(HomeLoadingStartState());
  
  if (loginStatus == null) {
    selectedLanguage = await AppSharedPreference.getSelectedLanguageCode();
    textDirection = await AppSharedPreference.getLanguageDirection();
    isDarkTheme = await AppSharedPreference.getDarkThemeStatus() ?? false;

    // Debugging logs to verify fetched values
    print("Selected Language: $selectedLanguage");
    print("Text Direction: $textDirection");
    print("Is Dark Theme: $isDarkTheme");

    loginStatus = await AppSharedPreference.getLoginStatus();
    
    if (userData == null) {
      var user = await AppSharedPreference.getUserDetails();
      if (user != "") {
        userData = UserDetails.fromJson(jsonDecode(user));
      }
    }
  }

  // Ensure the preferences were successfully retrieved
  if (selectedLanguage.isEmpty) {
    selectedLanguage = 'en';  // Default to English if empty
    print("No saved language, defaulting to English.");
  }
  if (textDirection.isEmpty) {
    textDirection = 'ltr';  // Default to LTR if empty
    print("No saved text direction, defaulting to LTR.");
  }

  // Proceed with the rest of the function
  late final PlatformWebViewControllerCreationParams params;
  
  // Perform WebView setup as you already did...
  // (Skipping for brevity)
  
  // Additional functionality continues here...
  
  emit(HomeLoadingStopState());
}


  Future<void> selectedCoordinateFunction(
      CoordinateOnTapEvent event, Emitter<HomeState> emit) async {
    selectedCoordinate = event.selectedIndex;
    emit(CoordinateOnTapState(selectedIndex: selectedCoordinate));
  }

  Future<void> chooseLayerPoiFunc(
      ChooseLayerForPOI event, Emitter<HomeState> emit) async {
    selectedLayerForPOI = event.selectedIndex;
    emit(DataUpdateState());
  }

  void _onTogglePasswordVisibility(
      TogglePasswordVisibilityEvent event, Emitter<HomeState> emit) {
    showPassword = !showPassword;
    emit(LoginUpdateState(
        showPassword: showPassword,
        isChecked: isChecked,
        showConfirmPassword: showConfirmPassword,
        showNewPassword: showNewPassword));
  }

  void _onToggleConfirmPasswordVisibility(
      ToggleConfirmPasswordVisibilityEvent event, Emitter<HomeState> emit) {
    showConfirmPassword = !showConfirmPassword;
    emit(
      LoginUpdateState(
          showPassword: showPassword,
          isChecked: isChecked,
          showConfirmPassword: showConfirmPassword,
          showNewPassword: showNewPassword),
    );
  }

  void _onToggleNewPasswordVisibility(
      ToggleNewPasswordVisibilityEvent event, Emitter<HomeState> emit) {
    showNewPassword = !showNewPassword;
    emit(
      LoginUpdateState(
          showPassword: showPassword,
          isChecked: isChecked,
          showConfirmPassword: showConfirmPassword,
          showNewPassword: showNewPassword),
    );
  }

  // Handler for toggling the remember me checkbox
  void _onToggleRememberMe(
      ToggleRememberMeEvent event, Emitter<HomeState> emit) {
    isChecked = !isChecked;
    emit(LoginUpdateState(
        showPassword: showPassword,
        isChecked: isChecked,
        showConfirmPassword: showConfirmPassword,
        showNewPassword: showNewPassword));
  }

  void changeToEditPage(ChangeToEditPageEvent event, Emitter<HomeState> emit) {
    isEditable = event.isEditable;
    emit(ChangeToEditPageState(isEditable: isEditable));
  }

  File? pickedFile;
  String fileName = '';
  List currentChoosenFile = [];

  void pickFileFunc(PickFileEvent event, Emitter<HomeState> emit) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['png', 'jpg', 'gif', 'mp4', 'mov', 'avi'],
    );
    if (result != null) {
      pickedFile = File(result.files.single.path!);
      fileName = result.files.first.name;
      // print(file.path.toString());
    } else {
      // User canceled the picker
    }
    emit(DataUpdateState());
  }

  Future<void> storeAttachment(
      StoreFileEvent event, Emitter<HomeState> emit) async {
    // emit(ChangePasswordLoadingState());
    currentChoosenFile
        .add({"image": pickedFile!, "name": fileName, "uploaded": false});
    pickedFile = null;
    fileName = '';
    emit(DataUpdateState());
  }

  bool isAdd = false;

  Future<void> userDataInit(
      UserDataInitEvent event, Emitter<HomeState> emit) async {
    userData = event.userDetails;
    emit(HomeUpdateState());
  }

  Future<void> addMediaImage(
      PickMediaEvent event, Emitter<HomeState> emit) async {
    final XFile? image = await picker.pickImage(source: event.source);
    mediaImage = image!.path;
    emit(DataUpdateState());
  }

  Future<void> editProfileImage(
      ProfileEditMediaEvent event, Emitter<HomeState> emit) async {
    final XFile? image = await picker.pickImage(source: event.source);
    profileEditImage = image!.path;
    emit(DataUpdateState());
  }

  Future<void> editMediaImage(
      PickMediaEditEvent event, Emitter<HomeState> emit) async {
    final XFile? image = await picker.pickImage(source: event.source);
    uploadEditPhotos = image!.path;
    emit(DataUpdateState());
  }

  Future<void> addMediaVideos(
      PickMultipleVideosEvent event, Emitter<HomeState> emit) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.video,
      allowMultiple: true,
    );

    if (result != null) {
      final List<String> videoPaths = result.paths.whereType<String>().toList();
      mediaVideos.addAll(videoPaths);
      emit(VideosUpdateState(videoThumbnails: videoPaths));
    }
  }

  void chooseClassificationFunc(
      ChooseClassificationEvent event, Emitter<HomeState> emit) {
    // mediaVideos[event.index] = event.newVideoPath;
    emit(ChooseClassificationState());
  }

  void onReplaceVideo(ReplaceVideoEvent event, Emitter<HomeState> emit) {
    mediaVideos[event.index] = event.newVideoPath;
    emit(VideosUpdateState(videoThumbnails: List.from(mediaVideos)));
  }

// Method to handle AddNewVideoEvent
  Future<void> onAddNewVideo(
      AddNewVideoEvent event, Emitter<HomeState> emit) async {
    mediaVideos.add(event.newVideoPath);
    emit(VideosUpdateState(videoThumbnails: List.from(mediaVideos)));
  }

  Future<void> onAddNewAudio(
      AddNewAudioEvent event, Emitter<HomeState> emit) async {
    mediaAudios.add(event.newAudioPath);
    emit(AudioUpdateState());
  }

  // List<FeaturesListData> searchFeatures = [];

  List searchAttachments = [];
  int searchedAttachments = 0;

  List bookmarksAttachments = [];

  FutureOr getLayers(GetLayersEvent event, Emitter<HomeState> emit) async {
    // isLoading = true;
    final data = await serviceLocator<HomeUsecase>().getLayers();
    data.fold(
      (error) {
        // isLoading = false;
        showToast(message: 'failed getting features');
      },
      (success) async {
        // printWrapped(success.layers.toString());
        layersList = success.layers[0]['layers'][0]['layers'];
        for (var e in layersList) {
          if (e['title'] == 'Terrestrial' ||
              e['title'] == 'Island' ||
              e['title'] == 'Marine') {
            e['show'] = true;
          } else {
            e['show'] = false;
          }
        }
        printWrapped('layers is $layersList');

        // isLoading = false;
        // feedbackNameController.text = '';
        // feedbackEmailController.text = '';
        // selectedFeedbackStatus = '';
        // feedbackDescriptionController.text = '';
        emit(DataUpdateState());
      },
    );
  }

  FutureOr onItemTappedEvent(
      ItemTappedEvent event, Emitter<HomeState> emit) async {
    highlightedItem = event.selectedItem;
    emit(TappedItemLoadingState());

    await Future.delayed(const Duration(seconds: 3));

    highlightedItem = null;
    emit(TappedItemLoadedState());
  }

  @override
  Future<void> close() {
    fEmailController.dispose();
    return super.close();
  }
}

class HomeUsecase {
  getLayers(){

  }
}
