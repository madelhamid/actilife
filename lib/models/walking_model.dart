class WalkingModel {
  final String id;
  final int steps;
  final String date;

  WalkingModel({
    required this.id,
    required this.steps,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'steps': steps,
      'date': date,
    };
  }

  factory WalkingModel.fromMap(Map<String, dynamic> map, String documentId) {
    return WalkingModel(
      id: documentId,
      steps: map['steps'] ?? 0,
      date: map['date']?.toString() ?? '',
    );
  }
}