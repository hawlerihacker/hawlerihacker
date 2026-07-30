import 'dart:async';
import "package:buckler_inspector/models/client.dart";
import "package:buckler_inspector/models/product.dart";
import "package:buckler_inspector/models/inspector_model.dart";
import "package:buckler_inspector/models/inspection.dart";
import "package:buckler_inspector/models/report.dart";
import "package:buckler_inspector/models/schedule_item.dart";
import "package:buckler_inspector/services/firebase_service.dart";

class DataService {
  DataService._();

  static final DataService instance = DataService._();

  final List<Client> clients = [
    Client(
      id: "c1",
      name: "Buckler Construction",
      companyName: "Buckler Pest Control",
      location: "Downtown",
      phone: "+1 555 0100",
    ),
  ];

  final List<Product> products = [
    Product(
      id: "p1",
      name: "EcoGuard",
      activeIngredient: "Permethrin",
      stockQuantity: 42,
    ),
  ];

  final List<InspectorModel> inspectors = [
    InspectorModel(
      id: "i1",
      name: "Mahmoud Hassan",
      role: InspectorRole.admin,
      email: "mahmoud@buckler.com",
    ),
    InspectorModel(
      id: "i2",
      name: "Sara Ali",
      role: InspectorRole.supervisor,
      email: "sara@buckler.com",
    ),
  ];

  final List<Inspection> inspections = [];

  final List<ScheduleItem> schedules = [
    ScheduleItem(
      id: "s1",
      task: "Routine inspection",
      clientName: "Buckler Construction",
      inspectorName: "Sara Ali",
      dateTime: DateTime.now().add(const Duration(days: 2, hours: 9)),
    ),
  ];

  List<Report> get reports => inspections
      .map((inspection) => Report.fromInspection(inspection))
      .toList();

  void addClient(Client client) {
    clients.add(client);
  }

  void updateClient(String id, Client updatedClient) {
    final index = clients.indexWhere((client) => client.id == id);
    if (index >= 0) {
      clients[index] = updatedClient;
    }
  }

  void deleteClient(String id) {
    clients.removeWhere((client) => client.id == id);
  }

  void addProduct(Product product) {
    products.add(product);
  }

  void updateProduct(String id, Product updatedProduct) {
    final index = products.indexWhere((product) => product.id == id);
    if (index >= 0) {
      products[index] = updatedProduct;
    }
  }

  void deleteProduct(String id) {
    products.removeWhere((product) => product.id == id);
  }

  void addInspector(InspectorModel inspector) {
    inspectors.add(inspector);
  }

  void updateInspector(String id, InspectorModel updatedInspector) {
    final index = inspectors.indexWhere((inspector) => inspector.id == id);
    if (index >= 0) {
      inspectors[index] = updatedInspector;
    }
  }

  void deleteInspector(String id) {
    inspectors.removeWhere((inspector) => inspector.id == id);
  }

  Future<void> addInspection(Inspection inspection) async {
    inspections.add(inspection);
    await FirebaseService.instance.saveInspection(inspection);
  }

  void addSchedule(ScheduleItem item) {
    schedules.add(item);
  }

  void deleteSchedule(String id) {
    schedules.removeWhere((item) => item.id == id);
  }
}
