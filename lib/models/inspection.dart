class Inspection {
  final String id;
  final String clientName;
  final String companyName;
  final String location;
  final String gpsLocation;
  final double? latitude;
  final double? longitude;
  final DateTime inspectionDate;
  final String inspectorName;
  final String pestType;
  final String infestationLevel;
  final String chemicalUsed;
  final String treatmentMethod;
  final String notes;
  final List<String> photoPaths;
  final String? pestAnalysisSummary;
  final String? aiRecommendation;

  Inspection({
    required this.id,
    required this.clientName,
    required this.companyName,
    required this.location,
    required this.gpsLocation,
    this.latitude,
    this.longitude,
    required this.inspectionDate,
    required this.inspectorName,
    required this.pestType,
    required this.infestationLevel,
    required this.chemicalUsed,
    required this.treatmentMethod,
    required this.notes,
    this.photoPaths = const [],
    this.pestAnalysisSummary,
    this.aiRecommendation,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'clientName': clientName,
      'companyName': companyName,
      'location': location,
      'gpsLocation': gpsLocation,
      'latitude': latitude,
      'longitude': longitude,
      'inspectionDate': inspectionDate.toIso8601String(),
      'inspectorName': inspectorName,
      'pestType': pestType,
      'infestationLevel': infestationLevel,
      'chemicalUsed': chemicalUsed,
      'treatmentMethod': treatmentMethod,
      'notes': notes,
      'photoPaths': photoPaths,
      'pestAnalysisSummary': pestAnalysisSummary,
      'aiRecommendation': aiRecommendation,
    };
  }

  factory Inspection.fromJson(Map<String, dynamic> json) {
    return Inspection(
      id: json['id']?.toString() ?? '',
      clientName: json['clientName']?.toString() ?? '',
      companyName: json['companyName']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      gpsLocation: json['gpsLocation']?.toString() ?? '',
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      inspectionDate: DateTime.tryParse(json['inspectionDate']?.toString() ?? '') ?? DateTime.now(),
      inspectorName: json['inspectorName']?.toString() ?? '',
      pestType: json['pestType']?.toString() ?? '',
      infestationLevel: json['infestationLevel']?.toString() ?? '',
      chemicalUsed: json['chemicalUsed']?.toString() ?? '',
      treatmentMethod: json['treatmentMethod']?.toString() ?? '',
      notes: json['notes']?.toString() ?? '',
      photoPaths: List<String>.from(json['photoPaths'] ?? []),
      pestAnalysisSummary: json['pestAnalysisSummary']?.toString(),
      aiRecommendation: json['aiRecommendation']?.toString(),
    );
  }
}
