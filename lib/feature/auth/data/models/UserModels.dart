class UserModel {
  final String uid;
  final String? email;
    final String? phone;

  final String? name;
  final String? profileImageUrl;
  final DateTime? createdAt;
  final String? status;
  final bool? isOnline;
  final DateTime? lastSeen;

  UserModel({
    required this.uid,
    required this.email,
    required this.name,
    required this.phone,
     this.profileImageUrl,
    this.createdAt,
    this.status,
    this.isOnline,
    this.lastSeen,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      profileImageUrl: map['profileImageUrl'] ?? '',
      phone:map['phone'] ?? '' ,
      createdAt: map['createdAt']?.toDate(),
      status: map['status'] ?? 'Hey there! I am using Chatty',
      isOnline: map['isOnline'] ?? false,
      lastSeen: map['lastSeen']?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'profileImageUrl': profileImageUrl,
      'createdAt': createdAt,
      'status': status,
      'phone':phone,
      'isOnline': isOnline,
      'lastSeen': lastSeen,
    };
  }

  UserModel copyWith({
    String? uid,
    String? email,
    String? name,
    String? profileImageUrl,
    DateTime? createdAt,
    String? status,
    bool? isOnline,
    String?phone,
    DateTime? lastSeen,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      phone: phone??this.phone,
      email: email ?? this.email,
      name: name ?? this.name,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
    );
  }
}