import 'package:cloud_firestore/cloud_firestore.dart';

class EventModel {
  String id;
  String title;
  String description;
  String mediaUrl;
  String mediaType;
  DateTime date;

  EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.mediaUrl,
    required this.mediaType,
    required this.date,
  });

  /// Convert EventModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      "title": title,
      "description": description,
      "mediaUrl": mediaUrl,
      "mediaType": mediaType,
      "date": Timestamp.fromDate(date), // Firestore timestamp
    };
  }

  /// Create EventModel from Firestore Map
  factory EventModel.fromMap(Map<String, dynamic> map) {
    return EventModel(
      id: map['id'] ?? '', // Firestore doc id
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      mediaUrl: map['mediaUrl'] ?? '',
      mediaType: map['mediaType'] ?? '',
      date: (map['date'] as Timestamp).toDate(),
    );
  }
}
