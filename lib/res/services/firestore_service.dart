import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:zptc_connect/res/models/event.dart';
import '../models/grievance.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // =========================
  // EVENTS
  // =========================

  /// Add new event (Admin)
  Future<void> addEvent(EventModel event) async {
    final docRef = (event.id.isEmpty)
        ? _db.collection('events').doc()
        : _db.collection('events').doc(event.id);

    try {
      await docRef.set(event.toMap());
    } catch (e) {
      throw Exception("Failed to add event: $e");
    }
  }

  /// Get all events once
  Future<List<EventModel>> getEvents() async {
    try {
      final snap =
          await _db.collection('events').orderBy('date', descending: true).get();
      return snap.docs.map((e) {
        final data = e.data();
        data['id'] = e.id;
        return EventModel.fromMap(data);
      }).toList();
    } catch (e) {
      throw Exception("Failed to fetch events: $e");
    }
  }

  /// Stream events for real-time updates
  Stream<List<EventModel>> streamEvents() {
    return _db
        .collection('events')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((e) {
              final data = e.data();
              data['id'] = e.id;
              return EventModel.fromMap(data);
            }).toList());
  }

    // USERS
  // =========================

  /// Create a new user
  Future<void> createUser(String uid, Map<String, dynamic> data) async {
    try {
      await _db.collection('users').doc(uid).set(data);
    } catch (e) {
      throw Exception("Failed to create user: $e");
    }
  }

  /// Get user data by UID
  Future<DocumentSnapshot<Map<String, dynamic>>> getUser(String uid) async {
    try {
      return await _db.collection('users').doc(uid).get();
    } catch (e) {
      throw Exception("Failed to get user: $e");
    }
  }

  // =========================
  // GRIEVANCES
  // =========================

  /// Raise grievance (Citizen)
  Future<void> raiseGrievance(Grievance grievance) async {
    final docRef = (grievance.id.isEmpty)
        ? _db.collection('grievances').doc()
        : _db.collection('grievances').doc(grievance.id);

    try {
      await docRef.set(grievance.toMap());
    } catch (e) {
      throw Exception("Failed to raise grievance: $e");
    }
  }

  /// Get all grievances once
  Future<List<Grievance>> getGrievances() async {
    try {
      final snap = await _db.collection('grievances').get();
      return snap.docs.map((e) {
        final data = e.data();
        data['id'] = e.id;
        return Grievance.fromMap(data);
      }).toList();
    } catch (e) {
      throw Exception("Failed to fetch grievances: $e");
    }
  }

  /// Stream grievances for real-time updates
  Stream<List<Grievance>> streamGrievances() {
    return _db
        .collection('grievances')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((e) {
              final data = e.data();
              data['id'] = e.id;
              return Grievance.fromMap(data);
            }).toList());
  }

  /// Stream grievances for a specific citizen
  Stream<List<Grievance>> streamGrievancesByCitizen(String citizenId) {
    return _db
        .collection('grievances')
        .where('citizenId', isEqualTo: citizenId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((e) {
              final data = e.data();
              data['id'] = e.id;
              return Grievance.fromMap(data);
            }).toList());
  }

  /// Update grievance (Super Admin)
  Future<void> updateGrievance(Grievance grievance) async {
    try {
      await _db.collection('grievances').doc(grievance.id).update(grievance.toMap());
    } catch (e) {
      throw Exception("Failed to update grievance: $e");
    }
  }

  /// Delete grievance (optional)
  Future<void> deleteGrievance(String grievanceId) async {
    try {
      await _db.collection('grievances').doc(grievanceId).delete();
    } catch (e) {
      throw Exception("Failed to delete grievance: $e");
    }
  }

  /// Delete event (optional)
  Future<void> deleteEvent(String eventId) async {
    try {
      await _db.collection('events').doc(eventId).delete();
    } catch (e) {
      throw Exception("Failed to delete event: $e");
    }
  }
}
