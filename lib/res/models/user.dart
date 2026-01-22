class UserModel {
  String uid;
  String name;
  String role; // admin, citizen, superadmin
  String phone;

  UserModel({required this.uid, required this.name, required this.role, required this.phone});

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'],
      name: map['name'],
      role: map['role'],
      phone: map['phone'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'role': role,
      'phone': phone,
    };
  }
}