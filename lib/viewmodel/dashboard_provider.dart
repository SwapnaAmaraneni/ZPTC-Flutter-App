import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class DashboardProvider with ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  final DatabaseReference _db = FirebaseDatabase.instance.ref();

  void setIsLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // Fetch the number of alerts (example counter)
  Future<int> fetchAlertCount() async {
    try {
      setIsLoading(true);
      final snapshot = await _db.child('alerts').get();
      setIsLoading(false);
      return snapshot.exists ? snapshot.children.length : 0;
    } catch (e) {
      setIsLoading(false);
      debugPrint('Firebase fetchAlertCount error: $e');
      return 0;
    }
  }

  // Write a test alert (optional)
  Future<void> addTestAlert(String message) async {
    try {
      setIsLoading(true);
      await _db.child('alerts').push().set({'message': message});
      setIsLoading(false);
    } catch (e) {
      setIsLoading(false);
      debugPrint('Firebase addTestAlert error: $e');
    }
  }
}