import 'package:flutter/cupertino.dart';
import 'package:zptc_connect/res/Routes/app_routes_const.dart';
import 'package:zptc_connect/view/dashboard_gridview.dart';
import 'package:zptc_connect/view/login.dart';
import 'package:zptc_connect/view/splash.dart';


class AppPages {
  static Map<String, WidgetBuilder> get routes {
    return {
      AppRoutes.splash: ((context) => const Splash()),
      AppRoutes.login: ((context) => const LoginPage()),
      AppRoutes.dashboardGridview: ((context) => const DashboardGridview()),
       };
  }
}
