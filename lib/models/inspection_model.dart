class InspectionModel {
  final String id;
  final String clientName;
  final String siteLocation;
  final String address;
  final String gpsLocation;
  final double? latitude;
  final double? longitude;
  final String inspectorName;
  final DateTime date;
  final List<String> imagePaths;
  final String pestName;
  final String riskLevel;
  final String possibleCause;
  final String recommendedTreatment;
  final String requiredAction;
  final String followUpSchedule;
  final String notes;

  InspectionModel({
    required this.id,
    required this.clientName,
    required this.siteLocation,
    required this.address,
    required this.gpsLocation,
    this.latitude,
    this.longitude,
    required this.inspectorName,
    required this.date,
    this.imagePaths = const [],
    required this.pestName,
    required this.riskLevel,
    required this.possibleCause,
    required this.recommendedTreatment,
    required this.requiredAction,
    required this.followUpSchedule,
    required this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'clientName': clientName,
      'siteLocation': siteLocation,
      'address': address,
      'gpsLocation': gpsLocation,
      'latitude': latitude,
      'longitude': longitude,
      'inspectorName': inspectorName,
      'date': date.toIso8601String(),
      'imagePaths': imagePaths,
      'pestName': pestName,
      'riskLevel': riskLevel,
      'possibleCause': possibleCause,
      'recommendedTreatment': recommendedTreatment,
      'requiredAction': requiredAction,
      'followUpSchedule': followUpSchedule,
      'notes': notes,
    };
  }

  factory InspectionModel.fromJson(Map<String, dynamic> json) {
    return InspectionModel(
      id: json['id']?.toString() ?? '',
      clientName: json['clientName']?.toString() ?? '',
      siteLocation: json['siteLocation']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      gpsLocation: json['gpsLocation']?.toString() ?? '',
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      inspectorName: json['inspectorName']?.toString() ?? '',
      date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
      imagePaths: List<String>.from(json['imagePaths'] ?? []),
      pestName: json['pestName']?.toString() ?? '',
      riskLevel: json['riskLevel']?.toString() ?? '',
      possibleCause: json['possibleCause']?.toString() ?? '',
      recommendedTreatment: json['recommendedTreatment']?.toString() ?? '',
      requiredAction: json['requiredAction']?.toString() ?? '',
      followUpSchedule: json['followUpSchedule']?.toString() ?? '',
      notes: json['notes']?.toString() ?? '',
    );
  }
}
