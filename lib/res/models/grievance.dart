class Grievance {
  String id;
  String citizenId;
  String description;
  String status; // Pending, In Progress, Resolved
  DateTime? scheduledDate;

  Grievance({required this.id, required this.citizenId, required this.description, this.status = 'Pending', this.scheduledDate});

  Map<String, dynamic> toMap() => {
        'id': id,
        'citizenId': citizenId,
        'description': description,
        'status': status,
        'scheduledDate': scheduledDate?.toIso8601String(),
      };

  factory Grievance.fromMap(Map<String, dynamic> map) => Grievance(
        id: map['id'],
        citizenId: map['citizenId'],
        description: map['description'],
        status: map['status'],
        scheduledDate: map['scheduledDate'] != null ? DateTime.parse(map['scheduledDate']) : null,
      );
}
