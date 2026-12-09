
enum ComplaintStatus {
  open,
  inProgress,
  complete,
}

class ComplaintModel {
  final String id;
  final String title;
  final String category;
  final String description;
  final String date;
  final ComplaintStatus status;

  const ComplaintModel({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.date,
    required this.status,
  });
}
