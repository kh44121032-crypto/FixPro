enum BookingStatus { pending, confirmed, completed, declined }
enum PaymentMethod { cash }

class Booking {
  final String id;
  final String customerId;
  final String workerId;
  final String workerName;
  final String customerName;
  final String service;
  final String date;
  final String price;
  final BookingStatus status;
  final String? description;
  final PaymentMethod paymentMethod;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? completedAt;

  Booking({
    required this.id,
    required this.customerId,
    required this.workerId,
    required this.workerName,
    required this.customerName,
    required this.service,
    required this.date,
    required this.price,
    required this.status,
    this.description,
    this.paymentMethod = PaymentMethod.cash,
    this.createdAt,
    this.updatedAt,
    this.completedAt,
  });

  String get statusText => ['Pending', 'Confirmed', 'Completed', 'Declined'][status.index];
  String get paymentMethodText => 'Cash';

  Booking copyWith({
    String? id, String? customerId, String? workerId, String? workerName,
    String? customerName, String? service, String? date, String? price,
    BookingStatus? status, String? description, PaymentMethod? paymentMethod,
    DateTime? createdAt, DateTime? updatedAt, DateTime? completedAt,
  }) => Booking(
    id: id ?? this.id, customerId: customerId ?? this.customerId, workerId: workerId ?? this.workerId,
    workerName: workerName ?? this.workerName, customerName: customerName ?? this.customerName,
    service: service ?? this.service, date: date ?? this.date, price: price ?? this.price,
    status: status ?? this.status, description: description ?? this.description,
    paymentMethod: paymentMethod ?? this.paymentMethod, createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt, completedAt: completedAt ?? this.completedAt,
  );

  factory Booking.fromJson(Map<String, dynamic> json) => Booking(
    id: json['id'] ?? '',
    customerId: json['customerId'] ?? '',
    workerId: json['workerId'] ?? '',
    workerName: json['workerName'] ?? '',
    customerName: json['customerName'] ?? '',
    service: json['service'] ?? '',
    date: json['date'] ?? '',
    price: json['price'] ?? '',
    status: json['status'] != null
        ? BookingStatus.values.firstWhere((e) => e.toString() == 'BookingStatus.${json['status']}', orElse: () => BookingStatus.pending)
        : BookingStatus.pending,
    description: json['description'],
    paymentMethod: PaymentMethod.cash,
    createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
    updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    completedAt: json['completedAt'] != null ? DateTime.parse(json['completedAt']) : null,
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'customerId': customerId, 'workerId': workerId,
    'workerName': workerName, 'customerName': customerName,
    'service': service, 'date': date, 'price': price,
    'status': status.toString().split('.').last,
    'description': description, 'paymentMethod': 'cash',
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
  };
}
