import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turkish_music_app/Core/Utils/widgets/error_internet_connection_page.dart';
import 'package:turkish_music_app/Features/Home_Page/Domain/new_album_repository.dart';
import 'package:turkish_music_app/Features/Home_Page/Presentation/Bloc/New_Album_Bloc/bloc.dart';
import 'Core/Const/app_router.dart';
import 'Core/Servises/permission_service.dart';
import 'Core/Utils/helpers/audio_handler.dart';
import 'Features/Authentication_Page/Domain/user_repository.dart';
import 'Features/Authentication_Page/Presentation/authenticate_page.dart';
import 'Features/Category_Songs_Page/Domain/category_item_repository.dart';
import 'Features/Category_Songs_Page/Domain/category_repository.dart';
import 'Features/Category_Songs_Page/Presentation/Bloc/category_bloc/bloc.dart';
import 'Features/Category_Songs_Page/Presentation/Bloc/category_item_bloc/bloc.dart';
import 'Features/Category_Songs_Page/Presentation/Bloc/category_songs_for_mini_player_bloc/bloc.dart';
import 'Features/Download_Page/Domain/download_repository.dart';
import 'Features/Download_Page/Presentation/Bloc/download_bloc/bloc.dart';
import 'Features/Main_Page/Domain/internet_repository.dart';
import 'Features/Main_Page/Presentation/Bloc/internet_conection_bloc/bloc.dart';
import 'Features/Main_Page/Presentation/main_page.dart';
import 'Features/New_Song_Page/Domain/new_song_repository.dart';
import 'Features/New_Song_Page/Presentation/Bloc/new_song_bloc/bloc.dart';
import 'Features/Play_Song_Page/Domain/loop_button_state_repository.dart';
import 'Features/Play_Song_Page/Domain/play_button_state_repository.dart';
import 'Features/Play_Song_Page/Presentation/Bloc/loop_button_state_bloc/bloc.dart';
import 'Features/Play_Song_Page/Presentation/Bloc/play_button_state_bloc/bloc.dart';
import 'Features/Play_Song_Page/Presentation/Bloc/song_control_bloc/audio_control_bloc.dart';
import 'Features/Playlist_Page/Domain/play_list_repository.dart';
import 'Features/Playlist_Page/Presentation/Bloc/play_list_bloc/bloc.dart';
import 'Features/Privacy_Screen_Page/privacy_screen.dart';
import 'Features/Profile_Page/Presentation/Bloc/user_bloc/fetch_user_bloc/bloc.dart';
import 'Features/Profile_Page/Presentation/Bloc/user_bloc/login_user_bloc/bloc.dart';
import 'Features/Profile_Page/Presentation/Bloc/user_bloc/login_user_exist_bloc/login_user_bloc.dart';
import 'Features/Profile_Page/Presentation/Bloc/user_bloc/register_user_bloc/bloc.dart';
import 'Features/Profile_Page/Presentation/Bloc/user_bloc/register_user_exist_bloc/reg_user_bloc.dart';
import 'Features/Recently_Played_List_Page/Domain/recently_play_song_repository.dart';
import 'Features/Recently_Played_List_Page/Presentation/Bloc/recently_play_song_bloc/bloc.dart';
import 'Features/Singer_Page/Domain/album_repository.dart';
import 'Features/Singer_Page/Domain/singer_repository.dart';
import 'Features/Singer_Page/Presentation/Bloc/album_bloc/bloc.dart';
import 'Features/Singer_Page/Presentation/Bloc/singer_bloc/bloc.dart';
import 'Features/Song_Page/Domain/song_repository.dart';
import 'Features/Song_Page/Presentation/Bloc/song_bloc/bloc.dart';


final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
FlutterLocalNotificationsPlugin();

FutureOr<void> main() async{

  final MyAudioHandler audioHandler;

  WidgetsFlutterBinding.ensureInitialized();

  // Permissions
  await PermissionService.requestStorage();

  // Load env
  await dotenv.load(fileName: ".env");

  // Init Audio Handler
  audioHandler = await AudioService.init(
    builder: () => MyAudioHandler(),
    config: AudioServiceConfig(
      androidNotificationChannelId: 'com.mycompany.myapp.channel.audio',
      androidNotificationChannelName: 'Music playback',
    ),
  );

  // SharedPreferences
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final bool isAgreed = prefs.getBool('isAgreed') ?? false;
  bool isLoggedIn = (prefs.getString('accessToken') == null)
      ? false
      : true;

  // Define the callback for notification responses
  void onNotificationResponse(NotificationResponse response) {
    if (response.actionId == 'id_open') {
      // Add logic to open or play the file
    } else if (response.actionId == 'id_dismiss') {
      // Handle dismiss action if needed
    }
  }

  // Initialize notification settings
  const AndroidInitializationSettings initializationSettingsAndroid =
  AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings initializationSettings =
  InitializationSettings(
    android: initializationSettingsAndroid,
  );

  await flutterLocalNotificationsPlugin.initialize(
    initializationSettings,
    onDidReceiveNotificationResponse: onNotificationResponse,);

  runApp(
    // DevicePreview(
    //   enabled: !kReleaseMode,
    //   builder: (context) =>
    AppStartDecider(isLoggedIn: isLoggedIn, isAgreed: isAgreed, audioHandler: audioHandler),
    // )
  );
}


class AppStartDecider  extends StatefulWidget {

  final bool isLoggedIn;
  final bool isAgreed;
  final MyAudioHandler audioHandler;

  AppStartDecider ({key, required this.isLoggedIn, required this.isAgreed, required this.audioHandler});

  @override
  State<AppStartDecider > createState() => _AppStartDeciderState();
}

class _AppStartDeciderState extends State<AppStartDecider > with WidgetsBindingObserver {

  final Connectivity _connectivity = Connectivity();

  late StreamSubscription<ConnectivityResult> _connectivitySubscription;

  late bool isOffline = false;

  Widget? firstScreen;

  @override
  void initState() {
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);
    checkInternetConnectionWithErrorHandling();

    requestNotificationPermission();
    WidgetsBinding.instance.addObserver(this);

    // === اینجاست که Delay اضافه می‌کنیم ===
    Future.delayed(const Duration(seconds: 1), () {
      setState(() {
        firstScreen = _decideFirstPage();
      });
    });

    super.initState();
  }

  @override
  void dispose() {
    _connectivitySubscription.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _updateConnectionStatus(ConnectivityResult result) async {
    setState(() {
    });
  }

  /// تعیین صفحه شروع
  Widget _decideFirstPage() {
    return widget.isAgreed
        ? isOffline
        ? widget.isLoggedIn
        ? MainPage()
        : AuthenticatePage()
        : const ErrorInternetConnectionPage()
        : TermsAndConditionsPage();
  }

  Future<void> checkInternetConnectionWithErrorHandling() async {
    ConnectivityResult result;
    try {
      result = await Connectivity().checkConnectivity();
    } on PlatformException {
      return;
    }

    isOffline = (result == ConnectivityResult.mobile ||
        result == ConnectivityResult.wifi ||
        result == ConnectivityResult.vpn);
  }

  void requestNotificationPermission() async {
    final plugin = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    if (plugin != null) {
      await plugin.requestNotificationsPermission();
    }
  }


  @override
  Widget build(BuildContext context) {

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => RegisterUserBloc(UserRepository())),
        BlocProvider(create: (_) => LoginUserBloc(UserRepository())),
        BlocProvider(create: (_) => RegUserExistBloc(UserRepository())),
        BlocProvider(create: (_) => LoginUserExistBloc(UserRepository())),
        BlocProvider(create: (_) => FetchUserBloc(UserRepository())),
        BlocProvider(create: (_) => SongBloc(SongRepository())),
        BlocProvider(create: (_) => NewSongBloc(NewSongRepository())),
        BlocProvider(create: (_) => NewAlbumBloc(NewAlbumRepository())),
        BlocProvider(create: (_) => AlbumBloc(AlbumRepository())),
        BlocProvider(create: (_) => SingerBloc(SingerRepository())),
        BlocProvider(create: (_) => InternetConnectionBloc(InternetConnectionRepository())),
        BlocProvider(create: (_) => AudioControlBloc(audioHandler: widget.audioHandler)),
        BlocProvider(create: (_) => CategoryBloc(CategoryRepository())),
        BlocProvider(create: (_) => PlaylistBloc(PlayListRepository())),
        BlocProvider(create: (_) => DownloadBloc(DownloadRepository())),
        BlocProvider(create: (_) => RecentlyPlaySongBloc(RecentlyPlaySongRepository())),
        BlocProvider(create: (_) => PlayButtonStateBloc(PlayButtonStateRepository())),
        BlocProvider(create: (_) => LoopButtonStateBloc(LoopButtonStateRepository())),
        BlocProvider(create: (_) => CategoryItemBloc(CategoryItemRepository())),
        BlocProvider(create: (_) => CategorySongForMiniPlayerBloc(CategoryItemRepository())),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(brightness: Brightness.dark),
        themeMode: ThemeMode.dark,
        routerConfig: AppRouter(firstScreen).router,
      )
    );
  }
}