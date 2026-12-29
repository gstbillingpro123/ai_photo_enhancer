import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'config/app_constants.dart';
import 'config/app_theme.dart';
import 'providers/app_state_provider.dart';
import 'screens_auth/login_screen.dart';
import 'screens_main/main_navigation_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppTheme.bgDeepBlack,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  final appState = AppStateProvider();
  await appState.initializeApp();

  runApp(
    ChangeNotifierProvider<AppStateProvider>.value(
      value: appState,
      child: const AiPhotoEnhancerApp(),
    ),
  );
}

class AiPhotoEnhancerApp extends StatelessWidget {
  const AiPhotoEnhancerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: Consumer<AppStateProvider>(
        builder: (context, appState, _) {
          if (appState.isLoggedIn) {
            return const MainNavigationScreen();
          }
          return const LoginScreen();
        },
      ),
    );
  }
}
