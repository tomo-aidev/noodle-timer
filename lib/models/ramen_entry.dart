class RamenEntry {
  final int? id;
  final String name;
  final String category;
  final int rating;
  final String comment;
  final String imageUri;
  final String createdAt;

  RamenEntry({
    this.id,
    required this.name,
    required this.category,
    this.rating = 3,
    this.comment = '',
    this.imageUri = '',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'category': category,
        'rating': rating,
        'comment': comment,
        'image_uri': imageUri,
        'created_at': createdAt,
      };

  factory RamenEntry.fromMap(Map<String, dynamic> map) => RamenEntry(
        id: map['id'] as int?,
        name: map['name'] as String,
        category: map['category'] as String,
        rating: map['rating'] as int? ?? 3,
        comment: map['comment'] as String? ?? '',
        imageUri: map['image_uri'] as String? ?? '',
        createdAt: map['created_at'] as String,
      );
}
