class FlowerPhoto {
  const FlowerPhoto({
    required this.id,
    required this.flowerId,
    required this.imageName,
    required this.isMain,
    this.takenAt,
  });

  final int id;
  final int flowerId;
  final String imageName;
  final bool isMain;
  final DateTime? takenAt;

  factory FlowerPhoto.fromMap(Map<String, Object?> map) {
    final takenAt = map['taken_at'] as String?;
    return FlowerPhoto(
      id: map['id'] as int,
      flowerId: map['flower_id'] as int,
      imageName: map['image_name'] as String,
      isMain: (map['is_main'] as int) == 1,
      takenAt: takenAt == null ? null : DateTime.tryParse(takenAt),
    );
  }
}
