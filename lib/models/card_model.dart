class CardModel {
  final int? id;
  final String name;
  final String suit;
  final String imageUrl;
  final int? folderId;
  final DateTime createdAt;

  CardModel({
    this.id,
    required this.name,
    required this.suit,
    required this.imageUrl,
    this.folderId,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'suit': suit,
        'imageUrl': imageUrl,
        'folderId': folderId,
        'createdAt': createdAt.toIso8601String(),
      };

  factory CardModel.fromMap(Map<String, dynamic> m) => CardModel(
        id: m['id'],
        name: m['name'],
        suit: m['suit'],
        imageUrl: m['imageUrl'],
        folderId: m['folderId'],
        createdAt: DateTime.parse(m['createdAt']),
      );
}
