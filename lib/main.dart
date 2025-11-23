import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turkish_music_app/Core/Utils/widgets/error_internet_connection_page.dart';
import 'package:flutter/foundation.dart';
import 'Core/Config/bloc_providers.dart';
import 'Core/Const/app_router.dart';
import 'Core/Servises/notification_service.dart';
import 'Core/Servises/permission_service.dart';
import 'Core/Utils/helpers/audio_handler.dart';
import 'Features/Authentication_Page/Presentation/authenticate_page.dart';
import 'Features/Main_Page/Presentation/main_page.dart';
import 'Features/Privacy_Screen_Page/privacy_screen.dart';
import 'package:device_preview/device_preview.dart';


final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
FlutterLocalNotificationsPlugin();

FutureOr<void> main() async{

  final MyAudioHandler audioHandler;

  WidgetsFlutterBinding.ensureInitialized();

  // Permissions
  await PermissionService.requestStorage();
  await NotificationService.init();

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
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (context) =>
    AppStartDecider(isLoggedIn: isLoggedIn, isAgreed: isAgreed, audioHandler: audioHandler),
    )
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
      providers: AppBlocProviders.providers(audioHandler: widget.audioHandler),
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(brightness: Brightness.dark),
        themeMode: ThemeMode.dark,
        routerConfig: AppRouter(firstScreen).router,
      )
    );
  }
}