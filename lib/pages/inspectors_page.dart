import "package:flutter/material.dart";
import "package:buckler_inspector/models/inspector_model.dart";
import "package:buckler_inspector/services/data_service.dart";

class InspectorsPage extends StatefulWidget {
  const InspectorsPage({super.key});

  static const routeName = "/inspectors";

  @override
  State<InspectorsPage> createState() => _InspectorsPageState();
}

class _InspectorsPageState extends State<InspectorsPage> {
  final data = DataService.instance;

  void _showInspectorDialog({InspectorModel? inspector}) {
    final nameController = TextEditingController(text: inspector?.name ?? "");
    final emailController = TextEditingController(text: inspector?.email ?? "");
    InspectorRole selectedRole = inspector?.role ?? InspectorRole.inspector;

    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(inspector == null ? "Add Inspector" : "Edit Inspector"),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(controller: nameController, decoration: const InputDecoration(labelText: "Name")),
                TextField(controller: emailController, decoration: const InputDecoration(labelText: "Email")),
                const SizedBox(height: 16),
                DropdownButtonFormField<InspectorRole>(
                  initialValue: selectedRole,
                  items: InspectorRole.values
                      .map((role) => DropdownMenuItem(value: role, child: Text(role.name.toUpperCase())))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      selectedRole = value;
                    }
                  },
                  decoration: const InputDecoration(labelText: "Role"),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            ElevatedButton(
              onPressed: () {
                final updatedInspector = InspectorModel(
                  id: inspector?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                  name: nameController.text.trim(),
                  email: emailController.text.trim(),
                  role: selectedRole,
                );
                if (inspector == null) {
                  data.addInspector(updatedInspector);
                } else {
                  data.updateInspector(inspector.id, updatedInspector);
                }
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

  void _deleteInspector(String id) {
    data.deleteInspector(id);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final inspectors = data.inspectors;
    return Scaffold(
      appBar: AppBar(
        title: const Text("Inspectors"),
        backgroundColor: Colors.green,
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: () => _showInspectorDialog()),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: inspectors.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final inspector = inspectors[index];
          return Card(
            elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: ListTile(
              title: Text(inspector.name),
              subtitle: Text("${inspector.email} • ${inspector.role.name.toUpperCase()}"),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(icon: const Icon(Icons.edit, color: Colors.green), onPressed: () => _showInspectorDialog(inspector: inspector)),
                  IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteInspector(inspector.id)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
