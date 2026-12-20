import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/job_model.dart';

final jobRepositoryProvider = Provider<JobRepository>((ref) {
  return JobRepository(FirebaseFirestore.instance);
});

final usersByIdProvider = StreamProvider.autoDispose<Map<String, Map<String, dynamic>>>((ref) {
  return ref.watch(jobRepositoryProvider).watchUsersById();
});

class JobRepository {
  final FirebaseFirestore _firestore;

  JobRepository(this._firestore);

  Stream<List<JobModel>> getAssignedJobs(String mechanicId) {
    return _firestore
        .collection('jobs')
        .where('assignedMechanicId', isEqualTo: mechanicId)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs
                .map((doc) => JobModel.fromMap(doc.id, doc.data()))
                .where((job) => job.status != 'completed')
                .toList());
  }

  Stream<List<JobModel>> getAllActiveJobs() {
    return _firestore
        .collection('jobs')
        .where('status', isNotEqualTo: 'completed')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => JobModel.fromMap(doc.id, doc.data())).toList());
  }

  Stream<List<JobModel>> getCustomerJobs(String customerId) {
    return _firestore
        .collection('jobs')
        .where('customerId', isEqualTo: customerId)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => JobModel.fromMap(doc.id, doc.data())).toList());
  }

  Stream<Map<String, Map<String, dynamic>>> watchUsersById() {
    return _firestore.collection('users').snapshots().map((snapshot) {
      return {
        for (final doc in snapshot.docs) doc.id: {'id': doc.id, ...doc.data()},
      };
    });
  }

  Future<List<Map<String, dynamic>>> getAvailableMechanics() async {
    final snapshot = await _firestore.collection('users').where('role', isEqualTo: 'mechanic').get();
    return snapshot.docs
        .where((doc) => doc.exists)
        .map((doc) => {'id': doc.id, ...doc.data()})
        .toList();
  }

  Future<Map<String, dynamic>> requireMechanicInDatabase(String mechanicId) async {
    if (mechanicId.trim().isEmpty) {
      throw Exception('Select a mechanic from the database.');
    }

    final doc = await _firestore.collection('users').doc(mechanicId).get();
    if (!doc.exists || doc.data() == null) {
      throw Exception('This mechanic is not in the database.');
    }

    final data = doc.data()!;
    final role = (data['role'] ?? '').toString().toLowerCase();
    if (role != 'mechanic') {
      throw Exception('Only mechanics saved in the database can be assigned.');
    }

    return {'id': doc.id, ...data};
  }

  Future<void> assignMechanicToJob(String jobId, String mechanicId) async {
    await requireMechanicInDatabase(mechanicId);
    await _firestore.collection('jobs').doc(jobId).update({
      'assignedMechanicId': mechanicId,
      'status': 'pending', // Reset to pending if assigned
    });
  }

  static String displayNameForUser(Map<String, dynamic>? user) {
    if (user == null) return '';
    final name = (user['name'] ?? '').toString().trim();
    if (name.isNotEmpty) return name;
    final email = (user['email'] ?? '').toString().trim();
    if (email.isNotEmpty) {
      final prefix = email.split('@').first.trim();
      return prefix.isNotEmpty ? prefix : email;
    }
    return 'Mechanic';
  }

  Future<void> createJob(JobModel job, String customerId) async {
    final data = job.toMap();
    data['customerId'] = customerId;
    await _firestore.collection('jobs').add(data);
  }

  Future<void> updateJobStatus(String jobId, String status) async {
    await _firestore.collection('jobs').doc(jobId).update({'status': status});
  }
  Future<void> updateMechanicNotes(String jobId, String notes) async {
    await _firestore.collection('jobs').doc(jobId).update({'mechanicNotes': notes});
  }

  Future<void> requestJobParts(String jobId, List<String> currentParts, String newPart) async {
    final updatedParts = List<String>.from(currentParts)..add(newPart);
    await _firestore.collection('jobs').doc(jobId).update({'requestedParts': updatedParts});
  }

  Future<void> updateJobQuote(String jobId, double amount) async {
    await _firestore.collection('jobs').doc(jobId).update({
      'quoteAmount': amount,
      'customerApproved': false, // Reset approval if quote changes
    });
  }
}
