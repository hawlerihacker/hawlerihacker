import "package:flutter/material.dart";
import "package:buckler_inspector/models/client.dart";
import "package:buckler_inspector/services/data_service.dart";

class ClientsPage extends StatefulWidget {
  const ClientsPage({super.key});

  static const routeName = "/clients";

  @override
  State<ClientsPage> createState() => _ClientsPageState();
}

class _ClientsPageState extends State<ClientsPage> {
  final data = DataService.instance;

  void _showClientDialog({Client? client}) {
    final nameController = TextEditingController(text: client?.name ?? "");
    final companyController = TextEditingController(text: client?.companyName ?? "");
    final locationController = TextEditingController(text: client?.location ?? "");
    final phoneController = TextEditingController(text: client?.phone ?? "");

    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(client == null ? "Add Client" : "Edit Client"),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: "Client Name"),
                ),
                TextField(
                  controller: companyController,
                  decoration: const InputDecoration(labelText: "Company Name"),
                ),
                TextField(
                  controller: locationController,
                  decoration: const InputDecoration(labelText: "Location"),
                ),
                TextField(
                  controller: phoneController,
                  decoration: const InputDecoration(labelText: "Phone"),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            ElevatedButton(
              onPressed: () {
                final updatedClient = Client(
                  id: client?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                  name: nameController.text.trim(),
                  companyName: companyController.text.trim(),
                  location: locationController.text.trim(),
                  phone: phoneController.text.trim(),
                );
                if (client == null) {
                  data.addClient(updatedClient);
                } else {
                  data.updateClient(client.id, updatedClient);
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

  void _deleteClient(String id) {
    data.deleteClient(id);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final clients = data.clients;
    return Scaffold(
      appBar: AppBar(
        title: const Text("Clients"),
        backgroundColor: Colors.green,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showClientDialog(),
            tooltip: "Add Client",
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: clients.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final client = clients[index];
          return Card(
            elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: ListTile(
              title: Text(client.name),
              subtitle: Text("${client.companyName} \u2022 ${client.location}"),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.green),
                    onPressed: () => _showClientDialog(client: client),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _deleteClient(client.id),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
