import "package:buckler_inspector/models/inspection.dart";

class Report {
  final String id;
  final String title;
  final DateTime date;
  final String summary;
  final String details;
  final List<String> photoPaths;

  Report({
    required this.id,
    required this.title,
    required this.date,
    required this.summary,
    required this.details,
    this.photoPaths = const [],
  });

  factory Report.fromInspection(Inspection inspection) {
    final coordinates = inspection.latitude != null && inspection.longitude != null
        ? '${inspection.latitude?.toStringAsFixed(6)}, ${inspection.longitude?.toStringAsFixed(6)}'
        : inspection.gpsLocation;

    return Report(
      id: inspection.id,
      title: 'Inspection Report - ${inspection.clientName}',
      date: inspection.inspectionDate,
      summary: '${inspection.pestType} • ${inspection.infestationLevel} • ${inspection.location}',
      details: '''Client: ${inspection.clientName}
Company: ${inspection.companyName}
Location: ${inspection.location}
Coordinates: $coordinates
Inspector: ${inspection.inspectorName}
Pest: ${inspection.pestType}
Risk: ${inspection.infestationLevel}
Chemical: ${inspection.chemicalUsed}
Treatment: ${inspection.treatmentMethod}
AI recommendation: ${inspection.aiRecommendation ?? 'Not available'}
Pest analysis summary: ${inspection.pestAnalysisSummary ?? 'Not available'}
Notes: ${inspection.notes}''',
      photoPaths: inspection.photoPaths,
    );
  }
}
