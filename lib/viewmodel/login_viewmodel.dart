import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:zptc_connect/res/Constants/string_constants.dart';
import 'package:zptc_connect/res/models/MemberType.dart';
import 'package:zptc_connect/view/dashboard_gridview.dart';

class LoginViewModel with ChangeNotifier {
  bool isLoading = false;
  bool get getIsLoadingStatus => isLoading;

  List<MemberType> allUsers = [];

  void setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  /// Fetch all users from Firebase
  Future<void> fetchAllUsers() async {
    setLoading(true);

    try {
      final ref = FirebaseDatabase.instance.ref("allLoginList");
      final snapshot = await ref.get();

      allUsers.clear();
      if (snapshot.exists) {
        for (var child in snapshot.children) {
          final map = child.value as Map<dynamic, dynamic>;
          allUsers.add(MemberType.fromMap(map));
        }
      }

      AppStrings.allLoginList = allUsers;
      debugPrint("Fetched ${allUsers.length} users from Firebase");
    } catch (e) {
      debugPrint("Firebase fetch error: $e");
    }

    setLoading(false);
  }

  /// Login method
  Future<void> login(BuildContext context, String mobile, String password) async {
    if (allUsers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please wait, loading user data...")),
      );
      return;
    }

    setLoading(true);

    MemberType? loggedInUser;

    for (var user in allUsers) {
      final userMobile = user.mobile?.toString().trim() ?? '';
      final userPassword = user.password?.toString().trim() ?? '';

      if (userMobile == mobile && userPassword == password) {
        loggedInUser = user;
        break;
      }
    }

    setLoading(false);

    if (loggedInUser != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DashboardGridview()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid mobile number or password")),
      );
    }
  }
}
