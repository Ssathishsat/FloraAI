class PlantCandidate {
  final String scientificName;
  final String commonName;
  final String? family;
  final double? score;
  final String? thumbnailUrl;

  const PlantCandidate({
    required this.scientificName,
    required this.commonName,
    this.family,
    this.score,
    this.thumbnailUrl,
  });

  factory PlantCandidate.fromJson(Map<String, dynamic> json) => PlantCandidate(
        scientificName: json['scientific_name'] as String,
        commonName: json['common_name'] as String,
        family: json['family'] as String?,
        score: (json['score'] as num?)?.toDouble(),
        thumbnailUrl: json['thumbnail_url'] as String?,
      );
}

class PlantIdentificationModel {
  final String scanId;
  final List<PlantCandidate> candidates;
  final bool isConfident;
  final bool needsBetterImage;
  final String? imageUrl;
  final DateTime? identifiedAt;

  const PlantIdentificationModel({
    required this.scanId,
    required this.candidates,
    this.isConfident = false,
    this.needsBetterImage = false,
    this.imageUrl,
    this.identifiedAt,
  });

  factory PlantIdentificationModel.fromJson(Map<String, dynamic> json) =>
      PlantIdentificationModel(
        scanId: json['scan_id'] as String,
        candidates: (json['candidates'] as List<dynamic>)
            .map((e) => PlantCandidate.fromJson(e as Map<String, dynamic>))
            .toList(),
        isConfident: (json['is_confident'] as bool?) ?? false,
        needsBetterImage: (json['needs_better_image'] as bool?) ?? false,
        imageUrl: json['image_url'] as String?,
        identifiedAt: json['identified_at'] != null
            ? DateTime.tryParse(json['identified_at'] as String)
            : null,
      );
}
