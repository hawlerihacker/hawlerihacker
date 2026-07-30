import "package:flutter/material.dart";
import "package:buckler_inspector/services/data_service.dart";
import "package:buckler_inspector/services/pdf_service.dart";

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  static const routeName = "/reports";

  @override
  Widget build(BuildContext context) {
    final reports = DataService.instance.reports;
    return Scaffold(
      appBar: AppBar(
        title: const Text("Reports"),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: reports.isEmpty
            ? const Center(child: Text("No reports yet."))
            : ListView.separated(
                itemCount: reports.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final report = reports[index];
                  return Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    child: ListTile(
                      title: Text(report.title),
                      subtitle: Text(report.summary),
                      trailing: IconButton(
                        icon: const Icon(Icons.picture_as_pdf, color: Colors.green),
                        onPressed: () async {
                          await PdfService.instance.exportReport(report);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Report exported to PDF")),
                          );
                        },
                      ),
                      onTap: () {
                        showDialog<void>(
                          context: context,
                          builder: (context) {
                            return AlertDialog(
                              title: Text(report.title),
                              content: SingleChildScrollView(
                                child: Text(report.details),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text("Close"),
                                ),
                              ],
                            );
                          },
                        );
                      },
                    ),
                  );
                },
              ),
      ),
    );
  }
}
