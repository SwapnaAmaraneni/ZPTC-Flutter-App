import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:provider/provider.dart';
import 'package:zptc_connect/res/Constants/app_colors.dart';
import 'package:zptc_connect/res/CustomAlerts/warning_alert.dart';
import 'package:zptc_connect/res/Reusable/app_input_text.dart';
import 'package:zptc_connect/res/Routes/app_routes_const.dart';
import 'package:zptc_connect/res/models/dashboard_gridview_model.dart';
import 'package:zptc_connect/view/side_menu_dashboard.dart';
import 'package:zptc_connect/viewmodel/dashboard_provider.dart';
import '../../res/Constants/string_constants.dart';
import '../../res/Constants/assets_path.dart';

class DashboardGridview extends StatefulWidget {
  const DashboardGridview({super.key});

  @override
  State<DashboardGridview> createState() => _DashboardGridviewState();
}

class _DashboardGridviewState extends State<DashboardGridview>
    with SingleTickerProviderStateMixin {
  late Animation<Color?> animation;
  late AnimationController controller;
  int counter = 0;

  List<GridListView> dashboardList = [
    GridListView(
      image: Image.asset(
        AssetPath.addMemberIcon,
        fit: BoxFit.fitWidth,
        height: 60,
        width: 60,
        color: Colors.white,
      ),
      title: AppStrings.dashBoardAddMember,
      navigateApproute: AppRoutes.addmemberview,
    ),
    GridListView(
      image: Image.asset(
        AssetPath.logo,
        fit: BoxFit.fitWidth,
        height: 60,
        width: 60,
        color: Colors.white,
      ),
      title: AppStrings.dashBoardupload,
      navigateApproute: AppRoutes.uploadevents,
    ),
  ];

  @override
  void initState() {
    super.initState();

    // Animation setup
    controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    final curve = CurvedAnimation(
      parent: controller,
      curve: Curves.bounceInOut,
    );
    animation = ColorTween(
      begin: Colors.red,
      end: Colors.purple,
    ).animate(curve);

    animation.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        controller.reverse();
      } else if (status == AnimationStatus.dismissed) {
        controller.forward();
      }
      setState(() {});
    });

    controller.forward();

    // Fetch counter from Firebase
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = Provider.of<DashboardProvider>(context, listen: false);
      counter = await provider.fetchAlertCount();
      setState(() {});
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<bool> _onBackPressed() async {
    return await showDialog(
          barrierDismissible: false,
          context: context,
          builder: (context) => WarningAlert(
            title: AppStrings.appTitle,
            descriptions:
                AppStrings.alertsTitleAreYouSure + AppStrings.alertsExitApp,
            buttonText2: AppStrings.alertsNo,
            buttonText1: AppStrings.alertsYes,
            img: Image.asset(AssetPath.warningBlueIcon),
            onButton2Pressed: () {
              Navigator.of(context).pop(false);
            },
            onButton1Pressed: () {
              SystemNavigator.pop();
            },
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    final dashboardProvider = Provider.of<DashboardProvider>(context);

    return WillPopScope(
      onWillPop: _onBackPressed,
      child: Stack(
        children: [
          Scaffold(
            backgroundColor: Colors.transparent,
            drawer: const SidemenuDashboard(),
            appBar: AppBar(
              backgroundColor: AppColors.primaryColorDark,
              iconTheme: const IconThemeData(color: Colors.white),
              title: const Text(
                AppStrings.dashboard,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.w400,
                ),
              ),
              centerTitle: true,
            ),
            body: Column(
              children: [
                // Header
                Container(
                  height: MediaQuery.of(context).size.height * 0.13,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryColorDark,
                    borderRadius: BorderRadius.only(
                      bottomRight: Radius.circular(50),
                    ),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 15, horizontal: 12),
                    child: AppInputText(
                      text: AppStrings.welcome,
                      colors: Colors.white,
                      size: 20,
                      weight: FontWeight.w400,
                    ),
                  ),
                ),

                // Grid
                Expanded(
                  child: Container(
                    color: AppColors.primaryColorDark,
                    child: Stack(
                      children: [
                        Container(
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(60),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 20,
                            horizontal: 8,
                          ),
                          child: Card(
                            elevation: 50,
                            shadowColor: AppColors.primaryColorDark,
                            child: GridView.builder(
                              padding: const EdgeInsets.symmetric(
                                vertical: 20,
                                horizontal: 5,
                              ),
                              itemCount: dashboardList.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    childAspectRatio: 4 / 3,
                                    crossAxisSpacing: 1,
                                    mainAxisSpacing: 1,
                                  ),
                              itemBuilder: (context, index) {
                                final dashboardData = dashboardList[index];
                                return GestureDetector(
                                  onTap: () async {
                                    if (dashboardData.navigateApproute !=
                                            null &&
                                        dashboardData
                                            .navigateApproute!
                                            .isNotEmpty) {
                                      Navigator.pushNamed(
                                        context,
                                        dashboardData.navigateApproute!,
                                      );
                                    }
                                  },
                                  child: Card(
                                    color: AppColors.primaryColorDark,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.max,
                                      children: [
                                        Expanded(
                                          flex: 2,
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                              top: 20.0,
                                            ),
                                            child: dashboardData.image,
                                          ),
                                        ),
                                        Expanded(
                                          flex: 1,
                                          child: Container(
                                            alignment: Alignment.center,
                                            child: Text(
                                              dashboardData.title ?? "",
                                              style: const TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            bottomSheet: Container(
              color: AppColors.primaryColorDark,
              child: Image.asset(
                AssetPath.footer,
                width: double.infinity,
                height: 40,
                color: Colors.white,
              ),
            ),
          ),

          // Loader overlay
          if (dashboardProvider.isLoading)
            Container(
              color: Colors.black45,
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}
