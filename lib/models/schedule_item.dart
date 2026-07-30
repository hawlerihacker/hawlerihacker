class ScheduleItem {
  final String id;
  final String task;
  final String clientName;
  final String inspectorName;
  final DateTime dateTime;

  ScheduleItem({
    required this.id,
    required this.task,
    required this.clientName,
    required this.inspectorName,
    required this.dateTime,
  });
}
