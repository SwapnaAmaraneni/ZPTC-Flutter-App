// import 'package:tgtwreis_attendance_app/view/video_recording_screen_view.dart';
import 'package:flutter/cupertino.dart';
import 'package:zptc_connect/routes/app_routes.dart';
import 'package:zptc_connect/view/role_selection.dart';
import 'package:zptc_connect/view/splash.dart';

class AppPages {
  static Map<String, WidgetBuilder> get routes {
    return {
      AppRoutes.splashView: ((context) => const Splash()),
      AppRoutes.dashboard: ((context) => const RoleSelectionScreen()),
    };
  }
}
