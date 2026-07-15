class Flower {
  const Flower({
    this.id,
    required this.name,
    this.dateOfBirth,
    this.size,
    this.notes,
    this.archived = false,
    this.imageName,
  });

  final int? id;
  final String name;
  final DateTime? dateOfBirth;
  final String? size;
  final String? notes;
  final bool archived;
  final String? imageName;

  Flower copyWith({
    int? id,
    String? name,
    DateTime? dateOfBirth,
    String? size,
    String? notes,
    bool? archived,
    String? imageName,
  }) {
    return Flower(
      id: id ?? this.id,
      name: name ?? this.name,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      size: size ?? this.size,
      notes: notes ?? this.notes,
      archived: archived ?? this.archived,
      imageName: imageName ?? this.imageName,
    );
  }

  factory Flower.fromMap(Map<String, Object?> map) {
    final date = map['dob'] as String?;
    return Flower(
      id: map['id'] as int,
      name: map['name'] as String,
      dateOfBirth: date == null ? null : DateTime.tryParse(date),
      size: map['size'] as String?,
      notes: map['notes'] as String?,
      archived: (map['archived'] as int) == 1,
      imageName: map['image_name'] as String?,
    );
  }

  Map<String, Object?> toMap() => {
    'name': name,
    'dob': dateOfBirth?.toIso8601String().split('T').first,
    'size': _nullIfEmpty(size),
    'notes': _nullIfEmpty(notes),
    'archived': archived ? 1 : 0,
    'updated_at': DateTime.now().toIso8601String(),
  };

  static String? _nullIfEmpty(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
