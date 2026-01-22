import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:zptc_connect/res/Reusable/internet_check_alert.dart';
import 'package:zptc_connect/res/Reusable/internet_connectivity.dart';
import 'package:zptc_connect/view/login.dart';

class SplashViewmodel extends ChangeNotifier {
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  /// Firebase email/password login
  Future<void> signInWithEmailAndPassword(BuildContext context) async {
    // 1️⃣ Check internet
    bool isConnected = await internetConnectivity();
    if (!isConnected) {
      _showNoInternetDialog(context);
      return;
    }

    setLoading(true);

    try {
      FirebaseAuth auth = FirebaseAuth.instance;

      UserCredential userCredential = await auth.signInWithEmailAndPassword(
        email: "swapnapragada@gmail.com",
        password: "mygmailpassword",
      );

      User? user = userCredential.user;

      if (user != null) {
        debugPrint("✅ Authentication Success: ${user.uid}");
        if (!context.mounted) return;

        // Navigate after successful login
        navigationFlow(context);
      }
    } on FirebaseAuthException catch (e) {
      String message;

      switch (e.code) {
        case 'invalid-email':
          message = "The email address is not valid.";
          break;
        case 'user-disabled':
          message = "This user has been disabled.";
          break;
        case 'user-not-found':
          message = "No user found for this email.";
          break;
        case 'wrong-password':
          message = "Wrong password provided.";
          break;
        case 'network-request-failed':
          message = "Network error. Please check your internet connection.";
          break;
        default:
          message = e.message ?? "Authentication failed. Try again.";
      }

      debugPrint("❌ Auth error: $message");
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 3),
        ),
      );
    } catch (e) {
      debugPrint("❌ Unknown error: $e");
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("An unexpected error occurred."),
          duration: Duration(seconds: 3),
        ),
      );
    } finally {
      setLoading(false);
    }
  }

  /// Navigation after successful login
  Future<void> navigationFlow(BuildContext context) async {
    bool isConnected = await internetConnectivity();
    if (!isConnected) {
      _showNoInternetDialog(context);
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
  }

  /// Show no internet alert
  void _showNoInternetDialog(BuildContext context) {
    if (!context.mounted) return;
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) => const InternetCheckAlert(),
    );
  }
}
