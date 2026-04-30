/// User Model
///
/// Represents a user (customer or worker)
/// Used for authentication and profile management
///
/// FIREBASE READY:
/// - uid: Firebase Auth UID (unique identifier)
/// - createdAt: Account creation timestamp
/// - updatedAt: Last profile update timestamp

enum UserType {
  customer,
  worker,
}

class User {
  final String uid; // Firebase Auth UID
  final String name;
  final String email;
  final String phone;
  final UserType userType;
  final String? location;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  User({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.userType,
    this.location,
    this.createdAt,
    this.updatedAt,
  });

  /// Get user type text for display
  String get userTypeText {
    switch (userType) {
      case UserType.customer:
        return 'Customer';
      case UserType.worker:
        return 'Worker';
    }
  }

  /// Check if user is a worker
  bool get isWorker => userType == UserType.worker;

  /// Check if user is a customer
  bool get isCustomer => userType == UserType.customer;

  /// Copy with method to update user
  User copyWith({
    String? uid,
    String? name,
    String? email,
    String? phone,
    UserType? userType,
    String? location,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      userType: userType ?? this.userType,
      location: location ?? this.location,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Convert JSON to User object (for Firestore)
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      uid: json['uid'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      userType: json['userType'] != null
          ? UserType.values.firstWhere(
              (e) => e.toString() == 'UserType.${json['userType']}',
              orElse: () => UserType.customer,
            )
          : UserType.customer,
      location: json['location'],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : null,
    );
  }

  /// Convert User object to JSON (for Firestore)
  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'userType': userType.toString().split('.').last,
      'location': location,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}
