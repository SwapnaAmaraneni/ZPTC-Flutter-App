import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zptc_connect/res/Constants/app_colors.dart';
import 'package:zptc_connect/res/Constants/assets_path.dart';
import '../../res/Constants/string_constants.dart';
import '../../res/CustomAlerts/warning_alert.dart';
import '../../res/Routes/app_routes_const.dart';

class SidemenuDashboard extends StatelessWidget {
  const SidemenuDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1E3C72), // Blue
              Color(0xFF2A5298), // Dark Blue
              Color(0xFF4CAF50), // Green
            ],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              _drawerHeader(),
              const SizedBox(height: 20),
              _menuItem(context, icon: Icons.home, title: "Home", onTap: () {
                Navigator.pushNamed(context, AppRoutes.dashboardGridview);
              }),
              _menuItem(context, icon: Icons.info_outline, title: "App Info", onTap: () {
                // Navigate to App Info screen
              }),
              const Divider(color: Colors.white54, indent: 20, endIndent: 20),
              _menuItem(context, icon: Icons.logout_outlined, title: "Logout", onTap: () => _logout(context)),
              _menuItem(context, icon: Icons.exit_to_app, title: "Exit", onTap: () => _exitApp(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _drawerHeader() {
    return DrawerHeader(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.05),
            Colors.white.withOpacity(0.0),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(AssetPath.logo, height: 80, width: 80),
          const SizedBox(height: 10),
          const Text(
            AppStrings.appTitle,
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
          ),
        ],
      ),
    );
  }

  Widget _menuItem(BuildContext context,
      {required IconData icon, required String title, required VoidCallback onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15), // Glass-like
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(icon, color: Colors.white, size: 28),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                      color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.white70),
            ],
          ),
        ),
      ),
    );
  }

  void _logout(BuildContext context) {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (_) => WarningAlert(
        title: AppStrings.appTitle,
        descriptions: AppStrings.alertsLogout,
        buttonText1: AppStrings.alertsYes,
        buttonText2: AppStrings.alertsNo,
        img: Image.asset(AssetPath.warningBlueIcon),
        onButton1Pressed: () {
          Navigator.pushReplacementNamed(context, AppRoutes.login);
        },
        onButton2Pressed: () => Navigator.pop(context),
      ),
    );
  }

  void _exitApp(BuildContext context) {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (_) => WarningAlert(
        title: AppStrings.appTitle,
        descriptions:
            AppStrings.alertsTitleAreYouSure + AppStrings.alertsExitApp,
        buttonText1: AppStrings.alertsYes,
        buttonText2: AppStrings.alertsNo,
        img: Image.asset(AssetPath.logo),
        onButton1Pressed: () {
          if (defaultTargetPlatform == TargetPlatform.android) {
            SystemNavigator.pop();
          } else {
            exit(0);
          }
        },
        onButton2Pressed: () => Navigator.pop(context),
      ),
    );
  }
}
