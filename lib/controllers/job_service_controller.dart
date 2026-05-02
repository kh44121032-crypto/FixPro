/// JobService Controller with Firebase Integration
///
/// Manages job service listings state and operations using Firestore
/// - Workers: create/delete their own service listings
/// - Customers: browse all available services
/// - Real-time service updates
///
/// Uses GetX for state management + Firestore for persistence

import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/job_service.dart';

class JobServiceController extends GetxController {
  // Firestore instance
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Observable lists
  final RxList<JobService> workerServices = <JobService>[].obs; // Worker's own services
  final RxList<JobService> allServices = <JobService>[].obs; // All services for marketplace

  // Loading state
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Listen to all services for customer marketplace
    _listenToAllServices();
  }

  /// Listen to all services in Firestore (for customer marketplace)
  /// This provides the real-time backend link.
  void _listenToAllServices() {
    _firestore.collection('jobServices').snapshots().listen((snapshot) {
      allServices.value = snapshot.docs.map((doc) {
        return JobService.fromJson({
          ...doc.data(),
          'id': doc.id,
        });
      }).toList();
    });
  }

  /// Listen to worker's own services (call this when worker logs in)
  void listenToWorkerServices(String workerId) {
    _firestore
        .collection('jobServices')
        .where('workerId', isEqualTo: workerId)
        .snapshots()
        .listen((snapshot) {
      workerServices.value = snapshot.docs.map((doc) {
        return JobService.fromJson({
          ...doc.data(),
          'id': doc.id,
        });
      }).toList();
    });
  }

  /// Get services filtered by category
  List<JobService> getServicesByCategory(String category) {
    if (category == 'All') {
      return allServices;
    }
    return allServices.where((s) => s.serviceName == category).toList();
  }

  /// Create new service listing in Firestore
  Future<void> createJobService({
    required String workerId,
    required String workerName,
    required String workerPhone,
    required String serviceName,
    required String price,
    String? description,
  }) async {
    try {
      isLoading.value = true;

      final newService = JobService(
        id: '', // Firestore will generate the ID
        workerId: workerId,
        workerName: workerName,
        workerPhone: workerPhone,
        serviceName: serviceName,
        price: price,
        description: description,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Add to Firestore
      await _firestore.collection('jobServices').add(newService.toJson());

      // Update worker's services list for customer discovery
      await _updateWorkerServices(workerId, serviceName);

      Get.snackbar(
        'Success',
        'Service listed',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to create service: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Delete service from Firestore
  Future<void> deleteJobService(String serviceId) async {
    try {
      await _firestore.collection('jobServices').doc(serviceId).delete();

      Get.snackbar(
        'Success',
        'Service deleted',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to delete service: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Update worker's services list when they add a job service
  /// This allows customers to find the worker via Workers tab filtering
  Future<void> _updateWorkerServices(String workerId, String serviceName) async {
    try {
      final workerDoc = await _firestore.collection('workers').doc(workerId).get();

      if (!workerDoc.exists) return;

      final data = workerDoc.data();
      final currentServices = List<String>.from(data?['services'] ?? []);

      // Only update if service not already in list
      if (!currentServices.contains(serviceName)) {
        currentServices.add(serviceName);
        await _firestore.collection('workers').doc(workerId).update({
          'services': currentServices,
        });
      }
    } catch (e) {
      // Silent fail - service was still created, just discovery might be affected
    }
  }
}
