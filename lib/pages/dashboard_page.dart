import "package:flutter/material.dart";
import "package:buckler_inspector/pages/new_inspection_page.dart";
import "package:buckler_inspector/pages/ai_assistant_page.dart";
import "package:buckler_inspector/pages/clients_page.dart";
import "package:buckler_inspector/pages/reports_page.dart";
import "package:buckler_inspector/pages/products_page.dart";
import "package:buckler_inspector/pages/inspectors_page.dart";
import "package:buckler_inspector/pages/schedule_page.dart";
import "package:buckler_inspector/pages/settings_page.dart";
import "package:buckler_inspector/services/data_service.dart";
import "package:buckler_inspector/widgets/section_card.dart";

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.onLogout});

  static const routeName = "/dashboard";

  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final data = DataService.instance;
    return Scaffold(
      appBar: AppBar(
        title: const Text("Buckler Inspector"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: onLogout,
            tooltip: "Logout",
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Dashboard",
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              "Welcome to Buckler Pest Control Management",
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                children: [
                  SectionCard(
                    icon: Icons.add_task,
                    title: "New Inspection",
                    subtitle: "Start a new pest control inspection",
                    onTap: () => Navigator.pushNamed(context, NewInspectionPage.routeName),
                  ),
                  SectionCard(
                    icon: Icons.smart_toy,
                    title: "AI Assistant",
                    subtitle: "Ask pest control questions and analyze site photos",
                    onTap: () => Navigator.pushNamed(context, AiAssistantPage.routeName),
                  ),
                  SectionCard(
                    icon: Icons.business,
                    title: "Clients",
                    subtitle: "Manage client contacts and locations",
                    onTap: () => Navigator.pushNamed(context, ClientsPage.routeName),
                  ),
                  SectionCard(
                    icon: Icons.assignment,
                    title: "Reports",
                    subtitle: "View and export inspection reports",
                    onTap: () => Navigator.pushNamed(context, ReportsPage.routeName),
                  ),
                  SectionCard(
                    icon: Icons.inventory,
                    title: "Products",
                    subtitle: "Track chemical products and stock",
                    onTap: () => Navigator.pushNamed(context, ProductsPage.routeName),
                  ),
                  SectionCard(
                    icon: Icons.people_outline,
                    title: "Inspectors",
                    subtitle: "Manage team members and roles",
                    onTap: () => Navigator.pushNamed(context, InspectorsPage.routeName),
                  ),
                  SectionCard(
                    icon: Icons.schedule,
                    title: "Schedule",
                    subtitle: "Inspectors calendar and assignments",
                    onTap: () => Navigator.pushNamed(context, SchedulePage.routeName),
                  ),
                  SectionCard(
                    icon: Icons.settings,
                    title: "Settings",
                    subtitle: "App preferences and company details",
                    onTap: () => Navigator.pushNamed(context, SettingsPage.routeName),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Quick stats",
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          const SizedBox(height: 12),
                          Text("Clients: ${data.clients.length}"),
                          Text("Inspections: ${data.inspections.length}"),
                          Text("Products: ${data.products.length}"),
                          Text("Inspectors: ${data.inspectors.length}"),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
