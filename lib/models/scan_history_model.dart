import 'plant_identification_model.dart';

class ScanHistoryItem {
  final String scanId;
  final String userId;
  final String? imageUrl;
  final PlantCandidate? topCandidate;
  final bool isConfident;
  final DateTime? scannedAt;

  const ScanHistoryItem({
    required this.scanId,
    required this.userId,
    this.imageUrl,
    this.topCandidate,
    this.isConfident = false,
    this.scannedAt,
  });

  factory ScanHistoryItem.fromJson(Map<String, dynamic> json) => ScanHistoryItem(
        scanId: json['scan_id'] as String,
        userId: json['user_id'] as String,
        imageUrl: json['image_url'] as String?,
        topCandidate: json['top_candidate'] != null
            ? PlantCandidate.fromJson(json['top_candidate'] as Map<String, dynamic>)
            : null,
        isConfident: (json['is_confident'] as bool?) ?? false,
        scannedAt: json['scanned_at'] != null
            ? DateTime.tryParse(json['scanned_at'] as String)
            : null,
      );
}
