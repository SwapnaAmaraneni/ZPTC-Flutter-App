import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:zptc_connect/res/Constants/app_colors.dart';
import 'package:zptc_connect/routes/app_pages.dart';
import 'package:zptc_connect/routes/app_routes.dart';
import 'package:zptc_connect/view/role_selection.dart';
import 'package:zptc_connect/view/splash.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: AppColors.primaryColorDark,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.primaryColorDark,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ZPTC App',
      debugShowCheckedModeBanner: false,

      /// Start with Splash
      initialRoute: AppRoutes.initial,

      /// Register all named routes
      routes: AppPages.routes,
      theme: ThemeData(
        textTheme: const TextTheme(bodyLarge: TextStyle(color: Colors.black)),
        appBarTheme: const AppBarTheme(
          iconTheme: IconThemeData(color: Colors.white),
        ),
        primaryColor: Colors.black,
        focusColor: Colors.black,
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: Colors.grey,
        ),
      ),
    );
  }
}
