class MascotAsset {
  String get state => category;

  final String id;
  final String mascotId;
  final String name;
  final String category;
  final String assetPath;
  final String animationType;
  final List<String> supportedTaskTypes;

  const MascotAsset({
    required this.id,
    required this.mascotId,
    required this.name,
    required this.category,
    required this.assetPath,
    this.animationType = "float",
    this.supportedTaskTypes = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "mascotId": mascotId,
      "name": name,
      "category": category,
      "assetPath": assetPath,
      "animationType": animationType,
      "supportedTaskTypes": supportedTaskTypes,
    };
  }

  factory MascotAsset.fromMap(Map<String, dynamic> map) {
    return MascotAsset(
      id: map["id"] ?? "",
      mascotId: map["mascotId"] ?? "",
      name: map["name"] ?? "",
      category: map["category"] ?? "idle",
      assetPath: map["assetPath"] ?? "",
      animationType: map["animationType"] ?? "float",
      supportedTaskTypes: List<String>.from(map["supportedTaskTypes"] ?? []),
    );
  }
}
