class Folder {
  final int? id;
  final String name;
  final String? previewImage;
  final DateTime createdAt;

  Folder({
    this.id,
    required this.name,
    this.previewImage,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'previewImage': previewImage,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Folder.fromMap(Map<String, dynamic> m) => Folder(
        id: m['id'],
        name: m['name'],
        previewImage: m['previewImage'],
        createdAt: DateTime.parse(m['createdAt']),
      );
}
