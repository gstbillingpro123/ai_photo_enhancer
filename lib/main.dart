import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'config/app_constants.dart';
import 'config/app_theme.dart';
import 'providers/app_state_provider.dart';
import 'screens_auth/login_screen.dart';
import 'screens_main/main_navigation_screen.dart';
import 'services/remote_catalog_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  RemoteCatalogService.syncCatalog();

  runApp(
    ChangeNotifierProvider(
      create: (_) => AppStateProvider(),
      child: const AiPhotoEnhancerApp(),
    ),
  );
}

class AiPhotoEnhancerApp extends StatelessWidget {
  const AiPhotoEnhancerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: appState.isLoggedIn
          ? const MainNavigationScreen()
          : const LoginScreen(),
    );
  }
}
