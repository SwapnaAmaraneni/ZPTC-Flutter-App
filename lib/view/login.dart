import 'dart:core';

import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:zptc_connect/res/Constants/app_colors.dart';
import 'package:zptc_connect/res/Constants/assets_path.dart';
import 'package:zptc_connect/res/Constants/string_constants.dart';
import 'package:zptc_connect/res/Reusable/app_input_text.dart';
import 'package:zptc_connect/res/Reusable/app_input_textfield.dart';
import 'package:zptc_connect/res/Reusable/button_component.dart';
import 'package:zptc_connect/res/Reusable/loader.dart';
import 'package:zptc_connect/res/Routes/app_routes_const.dart';
import 'package:zptc_connect/res/models/MemberType.dart';
import 'package:zptc_connect/view/dashboard_gridview.dart';
import 'package:zptc_connect/viewmodel/login_viewmodel.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final FocusScopeNode node = FocusScopeNode();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  bool isPasswordVisible = false;
  bool isLoading = false;

  List<MemberType> allLoginList = [];

  @override
  void initState() {
    super.initState();
    fetchAllLoginList(); // fetch users from Firebase
  }

  /// Validate login
  void login() {
    FocusScope.of(context).unfocus();

    if (formKey.currentState!.validate()) {
      setState(() {
        isLoading = true;
      });

      final mobile = mobileController.text.trim();
      final password = passwordController.text.trim();

      final matchedUser = allLoginList.firstWhere(
        (user) => user.mobile == mobile && user.password == password,
        orElse: () => MemberType(),
      );

      setState(() {
        isLoading = false;
      });

      if (matchedUser.mobile != null) {
        /*  ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Welcome ${matchedUser.name}'))); */

        // Navigate to next page here
        Navigator.pushReplacementNamed(context, AppRoutes.dashboardGridview);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invalid mobile number or password')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loginProvider = Provider.of<LoginViewModel>(context);

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) _backPressed();
      },
      child: Stack(
        children: [
          Scaffold(
            body: Stack(
              children: [
                // Background
                Container(
                  height: double.infinity,
                  width: double.infinity,
                  color:AppColors.primaryColorDark,
               /*    decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage(AssetPath.background),
                      fit: BoxFit.cover,
                    ),
                  ), */
                  child: Column(
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.15,
                      ),
                      const AppInputText(
                        text: AppStrings.appTitle,
                        colors: Colors.white,
                        size: 30,
                        weight: FontWeight.normal,
                      ),
                    ],
                  ),
                ),

                // Login Form
                Positioned(
                  top: MediaQuery.of(context).size.height * 0.25,
                  right: 0,
                  left: 0,
                  bottom: 0,
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(50),
                      ),
                    ),
                    child: SingleChildScrollView(
                      child: Form(
                        key: formKey,
                        child: Column(
                          children: [
                            const SizedBox(height: 20),

                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white, // optional background
                                image: DecorationImage(
                                  image: AssetImage(AssetPath.logo),
                                  fit: BoxFit
                                      .contain, // ensures full image fits inside circle
                                ),
                              ),
                            ),

                            // Card with Inputs
                            Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Card(
                                color: Colors.white,
                                shadowColor: AppColors.primaryColorDark,
                                elevation: 10,
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    children: [
                                      const AppInputText(
                                        text: AppStrings.loginText,
                                        colors: Colors.black,
                                        size: 20,
                                        weight: FontWeight.bold,
                                      ),
                                      const SizedBox(height: 16),

                                      // Mobile Number
                                      AppInputTextfield(
                                        length: 10,
                                        inputFormatters: [
                                          FilteringTextInputFormatter
                                              .digitsOnly,
                                        ],
                                        hintText: AppStrings.regFamHintMobile,
                                        nameController: mobileController,
                                        errorMessage:
                                            AppStrings.regFamErrorMsgMobile,
                                        inputType: TextInputType.number,
                                        obsecuretext: false,
                                        node: node,
                                        action: TextInputAction.next,
                                        onEditingComplete: () {},
                                      ),
                                      const SizedBox(height: 16),

                                      // Password
                                      AppInputTextfield(
                                        length: 20,
                                        hintText: AppStrings.regFamPassword,
                                        nameController: passwordController,
                                        errorMessage:
                                            AppStrings.regFamErrorMsgPassword,
                                        inputType: TextInputType.text,
                                        obsecuretext: true,
                                        node: node,
                                        action: TextInputAction.done,
                                        onEditingComplete: () {},
                                      ),
                                      const SizedBox(height: 24),

                                      // Login Button
                                      ButtonComponent(
                                        onPressed: () {
                                          FocusScope.of(context).unfocus();
                                          if (formKey.currentState!
                                              .validate()) {
                                            // Call the login method with mobile and password
                                            loginWithMobileAndPassword(
                                              context,
                                              mobileController.text.trim(),
                                              passwordController.text.trim(),
                                            );
                                          }
                                        },
                                        buttonText: AppStrings.loginText,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Loader
          if (isLoading || loginProvider.getIsLoadingStatus)
            const LoaderComponent(),
        ],
      ),
    );
  }

  /// Back button press
  Future<bool> _backPressed() async {
    SystemNavigator.pop();
    return true;
  }

  /// Fetch all users from Firebase
  void fetchAllLoginList() {
    DatabaseReference databaseEnumerator = FirebaseDatabase.instance.ref(
      "allLoginList",
    );

    databaseEnumerator.onValue.listen(
      (DatabaseEvent event) {
        final dataSnapshot = event.snapshot;
        List<MemberType> allLoginList = [];

        if (dataSnapshot.exists) {
          for (var child in dataSnapshot.children) {
            final map = child.value as Map<dynamic, dynamic>;
            allLoginList.add(MemberType.fromMap(map));
          }
        }

        AppStrings.allLoginList = allLoginList;
        debugPrint("Fetched ${allLoginList.length} members from Firebase");

        // Notify UI / enable login button
        setState(() {}); // optional if you have UI to show loading
      },
      onError: (error) {
        debugPrint("Database error: $error");
      },
    );
  }

  void loginWithMobileAndPassword(
    BuildContext context,
    String mobile,
    String password,
  ) {
    bool isAuthenticated = false;

    debugPrint(
      "Checking credentials against ${AppStrings.allLoginList.length} users",
    );

    for (var member in AppStrings.allLoginList) {
      debugPrint("Checking user ${member.mobile} / ${member.password}");
      if (member.mobile?.trim() == mobile.trim() &&
          member.password?.trim() == password.trim()) {
        isAuthenticated = true;
        break;
      }
    }

    if (isAuthenticated) {
      /*  ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Welcome ${loggedInUser!.name ?? 'User'}")),
    ); */
      // Navigate to home screen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const DashboardGridview()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid mobile number or password")),
      );
    }
  }
}
