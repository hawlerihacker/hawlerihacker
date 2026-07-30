enum InspectorRole { admin, supervisor, inspector }

class InspectorModel {
  final String id;
  final String name;
  final String email;
  final InspectorRole role;

  InspectorModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });
}
