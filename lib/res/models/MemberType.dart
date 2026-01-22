class MemberType {
  String? id;
  String? name;
  String? mobile;
  String? password;
  String? role;

  MemberType({
    this.id,
    this.name,
    this.mobile,
    this.password,
    this.role,
  });

  // Factory constructor to create MemberType from Firebase snapshot / map
  factory MemberType.fromMap(Map<dynamic, dynamic> map) {
    return MemberType(
      id: map['id'] as String?,
      name: map['name'] as String?,
      mobile: map['mobile'] as String?,
      password: map['password'] as String?,
      role: map['role'] as String?,
    );
  }

  // Convert MemberType to map (useful if you need to write to Firebase)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'mobile': mobile,
      'password': password,
      'role': role,
    };
  }
}
