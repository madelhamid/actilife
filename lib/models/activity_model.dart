class ActivityModel{
  final String activity_id;
  final String activity_name;
  final DateTime start_time;
  final DateTime end_time;
  final List<String> reminders;
  bool isDone;

  ActivityModel ({
  required this.activity_id,
  required this.activity_name,
  required this.start_time,
  required this.end_time,
  required this.reminders,
  this.isDone = false,
  
  });
}

