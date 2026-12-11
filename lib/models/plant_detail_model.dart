enum EdibilityStatus { edible, inedible, toxic, partsEdible, unknown }

EdibilityStatus _edibilityFromString(String? s) {
  return switch (s) {
    'edible' => EdibilityStatus.edible,
    'inedible' => EdibilityStatus.inedible,
    'toxic' => EdibilityStatus.toxic,
    'parts_edible' => EdibilityStatus.partsEdible,
    _ => EdibilityStatus.unknown,
  };
}

class ResearchReference {
  final String title;
  final String? authors;
  final String? year;
  final String? journal;
  final String? url;
  const ResearchReference({required this.title, this.authors, this.year, this.journal, this.url});
  factory ResearchReference.fromJson(Map<String, dynamic> json) => ResearchReference(
        title: json['title'] as String,
        authors: json['authors'] as String?,
        year: json['year'] as String?,
        journal: json['journal'] as String?,
        url: json['url'] as String?,
      );
}

class EdibilityInfo {
  final EdibilityStatus status;
  final List<String> edibleParts;
  final List<String> preparationRequirements;
  final List<String> allergyWarnings;
  final List<String> interactions;
  final String? notes;
  const EdibilityInfo({
    required this.status,
    this.edibleParts = const [],
    this.preparationRequirements = const [],
    this.allergyWarnings = const [],
    this.interactions = const [],
    this.notes,
  });
  factory EdibilityInfo.fromJson(Map<String, dynamic> json) => EdibilityInfo(
        status: _edibilityFromString(json['status'] as String?),
        edibleParts: _toStringList(json['edible_parts']),
        preparationRequirements: _toStringList(json['preparation_requirements']),
        allergyWarnings: _toStringList(json['allergy_warnings']),
        interactions: _toStringList(json['interactions']),
        notes: json['notes'] as String?,
      );
}

List<String> _toStringList(dynamic v) =>
    v == null ? [] : (v as List<dynamic>).map((e) => e.toString()).toList();

class PlantDetailModel {
  final String plantId;
  final String scientificName;
  final String commonName;
  final String? family;
  final String? category;
  final String? description;
  final String? imageUrl;
  final List<String> physicalCharacteristics;
  final List<String> habitatDistribution;
  final List<String> partsOfPlant;
  final List<String> foodAndCulinaryUses;
  final List<String> traditionalUses;
  final List<String> agriculturalUses;
  final List<String> commercialIndustrialUses;
  final List<String> traditionalMedicinalUses;
  final List<String> scientificallySupportedProperties;
  final String? evidenceLimitations;
  final List<String> toxicityWarnings;
  final List<String> safetyPrecautions;
  final List<String> informationSources;
  final EdibilityInfo? edibility;
  final List<ResearchReference> researchReferences;
  final DateTime? lastUpdated;

  const PlantDetailModel({
    required this.plantId,
    required this.scientificName,
    required this.commonName,
    this.family, this.category, this.description, this.imageUrl,
    this.physicalCharacteristics = const [],
    this.habitatDistribution = const [],
    this.partsOfPlant = const [],
    this.foodAndCulinaryUses = const [],
    this.traditionalUses = const [],
    this.agriculturalUses = const [],
    this.commercialIndustrialUses = const [],
    this.traditionalMedicinalUses = const [],
    this.scientificallySupportedProperties = const [],
    this.evidenceLimitations,
    this.toxicityWarnings = const [],
    this.safetyPrecautions = const [],
    this.informationSources = const [],
    this.edibility, this.researchReferences = const [],
    this.lastUpdated,
  });

  factory PlantDetailModel.fromJson(Map<String, dynamic> json) => PlantDetailModel(
        plantId: json['plant_id'] as String,
        scientificName: json['scientific_name'] as String,
        commonName: json['common_name'] as String,
        family: json['family'] as String?,
        category: json['category'] as String?,
        description: json['description'] as String?,
        imageUrl: json['image_url'] as String?,
        physicalCharacteristics: _toStringList(json['physical_characteristics']),
        habitatDistribution: _toStringList(json['habitat_distribution']),
        partsOfPlant: _toStringList(json['parts_of_plant']),
        foodAndCulinaryUses: _toStringList(json['food_culinary_uses']),
        traditionalUses: _toStringList(json['traditional_uses']),
        agriculturalUses: _toStringList(json['agricultural_uses']),
        commercialIndustrialUses: _toStringList(json['commercial_industrial_uses']),
        traditionalMedicinalUses: _toStringList(json['traditional_medicinal_uses']),
        scientificallySupportedProperties: _toStringList(json['scientifically_supported_properties']),
        evidenceLimitations: json['evidence_limitations'] as String?,
        toxicityWarnings: _toStringList(json['toxicity_warnings']),
        safetyPrecautions: _toStringList(json['safety_precautions']),
        informationSources: _toStringList(json['information_sources']),
        edibility: json['edibility'] != null
            ? EdibilityInfo.fromJson(json['edibility'] as Map<String, dynamic>)
            : null,
        researchReferences: (json['research_references'] as List<dynamic>? ?? [])
            .map((e) => ResearchReference.fromJson(e as Map<String, dynamic>))
            .toList(),
        lastUpdated: json['last_updated'] != null
            ? DateTime.tryParse(json['last_updated'] as String)
            : null,
      );
}
