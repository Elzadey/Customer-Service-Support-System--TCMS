import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:voxtel/features/home/models/complaiment_model.dart';

class ComplaintService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Save a new complaint for the currently logged-in customer.
  Future<void> addComplaint(ComplaintModel complaint) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in.');
    }

    await _firestore
        .collection('complaints')
        .doc(complaint.id)
        .set({
      'id': complaint.id,
      'userId': user.uid,
      'title': complaint.title,
      'category': complaint.category,
      'description': complaint.description,
      'date': complaint.date,
      'status': complaint.status.name,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Get complaints belonging to the currently logged-in customer.
  Stream<List<ComplaintModel>> getMyComplaints() {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in.');
    }

    return _firestore
        .collection('complaints')
        .where('userId', isEqualTo: user.uid)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();

        return ComplaintModel(
          id: data['id'] as String? ?? doc.id,
          title: data['title'] as String? ?? '',
          category: data['category'] as String? ?? '',
          description: data['description'] as String? ?? '',
          date: data['date'] as String? ?? '',
          status: _parseStatus(data['status']),
        );
      }).toList();
    });
  }

  ComplaintStatus _parseStatus(dynamic value) {
    switch (value) {
      case 'inProgress':
        return ComplaintStatus.inProgress;
      case 'complete':
        return ComplaintStatus.complete;
      case 'open':
      default:
        return ComplaintStatus.open;
    }
  }
}