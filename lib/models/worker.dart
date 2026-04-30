/// Worker Model
///
/// Represents a service worker (plumber, electrician, etc.)
/// Used in HomeScreen and booking flow
///
/// FIREBASE READY:
/// - id: Firestore document ID (String)
/// - userId: Firebase Auth UID (links to User document)
/// - createdAt: Profile creation timestamp
/// - updatedAt: Last update timestamp

class Worker {
  final String id; // Firestore document ID
  final String userId; // Firebase Auth UID (reference to users collection)
  final String name;
  final String specialty;
  final double rating;
  final String about;
  final String email;
  final String phone;
  final String location;
  final int totalBookings;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Worker({
    required this.id,
    required this.userId,
    required this.name,
    required this.specialty,
    required this.rating,
    this.about = '',
    this.email = '',
    this.phone = '',
    this.location = '',
    this.totalBookings = 0,
    this.createdAt,
    this.updatedAt,
  });

  /// Convert JSON to Worker object (for Firestore)
  factory Worker.fromJson(Map<String, dynamic> json) {
    return Worker(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      name: json['name'] ?? '',
      specialty: json['specialty'] ?? '',
      rating: (json['rating'] ?? 0).toDouble(),
      about: json['about'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      location: json['location'] ?? '',
      totalBookings: json['totalBookings'] ?? 0,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : null,
    );
  }

  /// Convert Worker object to JSON (for Firestore)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'specialty': specialty,
      'rating': rating,
      'about': about,
      'email': email,
      'phone': phone,
      'location': location,
      'totalBookings': totalBookings,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}
