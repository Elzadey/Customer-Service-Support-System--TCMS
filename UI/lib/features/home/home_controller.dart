
import 'package:flutter/material.dart';
import 'package:voxtel/features/complaiment/services/complaiment_service.dart';
import 'package:voxtel/features/complaiment/complaiment_sccreen.dart';
import 'package:voxtel/features/home/models/complaiment_model.dart';

class HomeController extends ChangeNotifier {
  final ComplaintService _complaintService = ComplaintService();

  late final Stream<List<ComplaintModel>> complaintsStream;

  int selectedIndex = 0;

  HomeController() {
    complaintsStream = _complaintService.getMyComplaints();
  }

  // Change Bottom Navigation tab.
  void onNavigationTap(int index) {
    selectedIndex = index;
    notifyListeners();
  }

  // Open Create Complaint Screen.
  Future<void> onCreateComplaint(BuildContext context) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => const CreateComplaintScreen(),
      ),
    );

    if (result == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Complaint submitted successfully.'),
        ),
      );
    }
  }
}
