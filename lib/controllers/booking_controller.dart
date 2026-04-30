/// Booking Controller with Firebase Integration
///
/// Manages booking state and operations using Firestore
/// - Create new bookings
/// - Real-time booking updates
/// - Worker: accept/reject bookings
/// - Track booking status
///
/// Uses GetX for state management + Firestore for persistence

import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/booking.dart';
import '../models/worker.dart' as models;
import '../models/job_service.dart';
import 'auth_controller.dart';

class BookingController extends GetxController {
  // Firestore instance
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Observable list of bookings
  final RxList<Booking> bookings = <Booking>[].obs;

  // Currently selected worker for booking
  final Rx<models.Worker?> selectedWorker = Rx<models.Worker?>(null);

  // Booking form data
  final RxString selectedService = ''.obs;
  final RxString selectedDate = ''.obs;
  final RxString description = ''.obs;

  // Loading state
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Listen to bookings in real-time with user filtering
    _listenToBookings();
  }

  /// Reinitialize bookings listener (call after login)
  void reinitializeListener() {
    _listenToBookings();
  }

  /// Listen to bookings collection in Firestore (filtered by user role)
  void _listenToBookings() {
    final authController = Get.find<AuthController>();
    final user = authController.currentUser.value;

    if (user == null) return;

    if (user.isWorker) {
      // Worker: only show their jobs
      _firestore
          .collection('bookings')
          .where('workerId', isEqualTo: user.uid)
          .snapshots()
          .listen((snapshot) {
        bookings.value = snapshot.docs.map((doc) {
          return Booking.fromJson({
            ...doc.data(),
            'id': doc.id,
          });
        }).toList();
      });
    } else {
      // Customer: only show their bookings
      _firestore
          .collection('bookings')
          .where('customerId', isEqualTo: user.uid)
          .snapshots()
          .listen((snapshot) {
        bookings.value = snapshot.docs.map((doc) {
          return Booking.fromJson({
            ...doc.data(),
            'id': doc.id,
          });
        }).toList();
      });
    }
  }

  /// Get bookings by status
  List<Booking> getBookingsByStatus(BookingStatus status) {
    return bookings.where((b) => b.status == status).toList();
  }

  /// Get pending bookings count
  int get pendingCount =>
      bookings.where((b) => b.status == BookingStatus.pending).length;

  /// Get confirmed bookings count
  int get confirmedCount =>
      bookings.where((b) => b.status == BookingStatus.confirmed).length;

  /// Get completed bookings count
  int get completedCount =>
      bookings.where((b) => b.status == BookingStatus.completed).length;

  /// Select worker for booking
  void selectWorker(models.Worker worker) {
    selectedWorker.value = worker;
    selectedService.value = ''; // Reset form
    selectedDate.value = '';
    description.value = '';
  }

  /// Create new booking in Firestore
  Future<void> createBooking({
    required String customerId,
    required String customerName,
  }) async {
    if (selectedWorker.value == null) {
      Get.snackbar('Error', 'No worker selected');
      return;
    }

    if (selectedService.value.isEmpty ||
        selectedDate.value.isEmpty) {
      Get.snackbar('Error', 'Please fill all required fields');
      return;
    }

    try {
      isLoading.value = true;

      final newBooking = Booking(
        id: '', // Firestore will generate the ID
        customerId: customerId,
        workerId: selectedWorker.value!.userId,
        workerName: selectedWorker.value!.name,
        customerName: customerName,
        service: selectedService.value,
        date: selectedDate.value,
        price: '',
        status: BookingStatus.pending,
        description: description.value,
        paymentMethod: PaymentMethod.cash,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Add to Firestore
      await _firestore.collection('bookings').add(newBooking.toJson());

      // Reset form
      resetForm();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to create booking: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Accept booking (worker side) - Update in Firestore
  Future<void> acceptBooking(String bookingId) async {
    try {
      await _firestore.collection('bookings').doc(bookingId).update({
        'status': BookingStatus.confirmed.toString().split('.').last,
        'updatedAt': DateTime.now().toIso8601String(),
      });

      Get.closeCurrentSnackbar();
      Get.snackbar(
        'Success',
        'Booking accepted',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.closeCurrentSnackbar();
      Get.snackbar(
        'Error',
        'Failed to accept booking',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Decline booking (worker side) - Update in Firestore
  Future<void> declineBooking(String bookingId) async {
    try {
      await _firestore.collection('bookings').doc(bookingId).update({
        'status': BookingStatus.declined.toString().split('.').last,
        'updatedAt': DateTime.now().toIso8601String(),
      });

      Get.closeCurrentSnackbar();
      Get.snackbar(
        'Success',
        'Booking declined',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.closeCurrentSnackbar();
      Get.snackbar(
        'Error',
        'Failed to decline booking',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Complete booking - Update in Firestore
  Future<void> completeBooking(String bookingId) async {
    try {
      final now = DateTime.now();
      await _firestore.collection('bookings').doc(bookingId).update({
        'status': BookingStatus.completed.toString().split('.').last,
        'updatedAt': now.toIso8601String(),
        'completedAt': now.toIso8601String(),
      });

      Get.closeCurrentSnackbar();
      Get.snackbar(
        'Success',
        'Booking completed',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.closeCurrentSnackbar();
      Get.snackbar(
        'Error',
        'Failed to complete booking',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Create booking from JobService (service-centric booking)
  Future<void> createBookingFromService({
    required JobService service,
    required String customerId,
    required String customerName,
    required String date,
    String description = '',
  }) async {
    try {
      isLoading.value = true;

      final newBooking = Booking(
        id: '', // Firestore will generate the ID
        customerId: customerId,
        workerId: service.workerId,
        workerName: service.workerName,
        customerName: customerName,
        service: service.serviceName,
        date: date,
        price: service.price,
        status: BookingStatus.pending,
        description: description,
        paymentMethod: PaymentMethod.cash,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Add to Firestore
      await _firestore.collection('bookings').add(newBooking.toJson());

      // Reset form
      resetForm();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to create booking: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Reset booking form
  void resetForm() {
    selectedService.value = '';
    selectedDate.value = '';
    description.value = '';
  }
}
