import "package:flutter/material.dart";
import "package:buckler_inspector/models/schedule_item.dart";
import "package:buckler_inspector/services/data_service.dart";

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  static const routeName = "/schedule";

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  final data = DataService.instance;

  void _showScheduleDialog() {
    final taskController = TextEditingController();
    final clientController = TextEditingController();
    final inspectorController = TextEditingController();
    DateTime selectedDate = DateTime.now();

    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Add Schedule"),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(controller: taskController, decoration: const InputDecoration(labelText: "Task")),
                TextField(controller: clientController, decoration: const InputDecoration(labelText: "Client")),
                TextField(controller: inspectorController, decoration: const InputDecoration(labelText: "Inspector")),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now().subtract(const Duration(days: 365)),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      selectedDate = picked;
                    }
                  },
                  child: const Text("Select Date"),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            ElevatedButton(
              onPressed: () {
                final item = ScheduleItem(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  task: taskController.text.trim(),
                  clientName: clientController.text.trim(),
                  inspectorName: inspectorController.text.trim(),
                  dateTime: selectedDate,
                );
                data.addSchedule(item);
                setState(() {});
                Navigator.pop(context);
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  void _deleteSchedule(String id) {
    data.deleteSchedule(id);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final schedules = data.schedules;
    return Scaffold(
      appBar: AppBar(
        title: const Text("Schedule"),
        backgroundColor: Colors.green,
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: _showScheduleDialog),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: schedules.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final item = schedules[index];
          return Card(
            elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: ListTile(
              title: Text(item.task),
              subtitle: Text("${item.clientName} • ${item.inspectorName}"),
              trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteSchedule(item.id)),
            ),
          );
        },
      ),
    );
  }
}
