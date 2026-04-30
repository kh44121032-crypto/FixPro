/// Worker Controller with Firebase Integration
///
/// Manages worker profiles and listings using Firestore
/// - Real-time worker list updates
/// - Create worker profile on signup
/// - Search and filter workers
///
/// Uses GetX for state management + Firestore for persistence

import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/worker.dart' as models;

class WorkerController extends GetxController {
  // Firestore instance
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Observable list of workers
  final RxList<models.Worker> workers = <models.Worker>[].obs;

  // Loading state
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Listen to workers in real-time
    _listenToWorkers();
  }

  /// Listen to workers collection in Firestore (real-time updates)
  void _listenToWorkers() {
    _firestore.collection('workers').snapshots().listen((snapshot) {
      workers.value = snapshot.docs.map((doc) {
        return models.Worker.fromJson({
          ...doc.data(),
          'id': doc.id,
        });
      }).toList();
    });
  }

  /// Create worker profile in Firestore (called during signup)
  Future<void> createWorkerProfile({
    required String userId,
    required String name,
    required String email,
    required String phone,
    required String location,
    String about = '',
  }) async {
    try {
      isLoading.value = true;

      final workerData = models.Worker(
        id: '', // Firestore will generate
        userId: userId,
        name: name,
        specialty: '',
        rating: 0.0,
        about: about,
        email: email,
        phone: phone,
        location: location,
        totalBookings: 0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _firestore.collection('workers').add(workerData.toJson());

      Get.snackbar(
        'Success',
        'Worker profile created successfully!',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to create worker profile: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Get workers by specialty
  List<models.Worker> getWorkersBySpecialty(String specialty) {
    return workers.where((w) => w.specialty == specialty).toList();
  }

  /// Search workers by name or specialty
  List<models.Worker> searchWorkers(String query) {
    final lowerQuery = query.toLowerCase();
    return workers.where((w) {
      return w.name.toLowerCase().contains(lowerQuery) ||
          w.specialty.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  /// Get top rated workers
  List<models.Worker> getTopRatedWorkers({int limit = 10}) {
    final sorted = List<models.Worker>.from(workers);
    sorted.sort((a, b) => b.rating.compareTo(a.rating));
    return sorted.take(limit).toList();
  }
}
