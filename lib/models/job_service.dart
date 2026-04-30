/// JobService Model
///
/// Represents a service listing created by a worker
/// Used in worker_jobs_screen (My Services tab) and customer marketplace
///
/// FIREBASE READY:
/// - id: Firestore document ID (String)
/// - workerId: Firebase Auth UID of worker
/// - createdAt: Service creation timestamp
/// - updatedAt: Last update timestamp

class JobService {
  final String id; // Firestore document ID
  final String workerId; // Firebase Auth UID
  final String workerName;
  final String workerPhone;
  final String serviceName;
  final String price;
  final String? description;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  JobService({
    required this.id,
    required this.workerId,
    required this.workerName,
    required this.workerPhone,
    required this.serviceName,
    required this.price,
    this.description,
    this.createdAt,
    this.updatedAt,
  });

  /// Copy with method to update service
  JobService copyWith({
    String? id,
    String? workerId,
    String? workerName,
    String? workerPhone,
    String? serviceName,
    String? price,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return JobService(
      id: id ?? this.id,
      workerId: workerId ?? this.workerId,
      workerName: workerName ?? this.workerName,
      workerPhone: workerPhone ?? this.workerPhone,
      serviceName: serviceName ?? this.serviceName,
      price: price ?? this.price,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Convert JSON to JobService object (for Firestore)
  factory JobService.fromJson(Map<String, dynamic> json) {
    return JobService(
      id: json['id'] ?? '',
      workerId: json['workerId'] ?? '',
      workerName: json['workerName'] ?? '',
      workerPhone: json['workerPhone'] ?? '',
      serviceName: json['serviceName'] ?? '',
      price: json['price'] ?? '',
      description: json['description'],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : null,
    );
  }

  /// Convert JobService object to JSON (for Firestore)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'workerId': workerId,
      'workerName': workerName,
      'workerPhone': workerPhone,
      'serviceName': serviceName,
      'price': price,
      'description': description,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}
