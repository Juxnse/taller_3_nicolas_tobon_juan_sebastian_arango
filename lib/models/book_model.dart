class BookModel {
  final int? id;
  final String title;
  final String author;
  final int year;
  final int pages;
  final int rating;
  final bool read;
  final DateTime updatedAt;
  final bool pendingSync;

  const BookModel({
    this.id,
    required this.title,
    required this.author,
    required this.year,
    required this.pages,
    required this.rating,
    required this.read,
    required this.updatedAt,
    required this.pendingSync,
  });

  BookModel copyWith({
    int? id,
    String? title,
    String? author,
    int? year,
    int? pages,
    int? rating,
    bool? read,
    DateTime? updatedAt,
    bool? pendingSync,
  }) {
    return BookModel(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      year: year ?? this.year,
      pages: pages ?? this.pages,
      rating: rating ?? this.rating,
      read: read ?? this.read,
      updatedAt: updatedAt ?? this.updatedAt,
      pendingSync: pendingSync ?? this.pendingSync,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'author': author,
      'year': year,
      'pages': pages,
      'rating': rating,
      'read': read,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory BookModel.fromFirestore(Map<String, dynamic> map, {required int id}) {
    return BookModel(
      id: id,
      title: map['title'] as String? ?? '',
      author: map['author'] as String? ?? '',
      year: map['year'] as int? ?? 0,
      pages: map['pages'] as int? ?? 0,
      rating: map['rating'] as int? ?? 0,
      read: map['read'] as bool? ?? false,
      updatedAt: DateTime.tryParse(map['updatedAt'] as String? ?? '') ?? DateTime.now(),
      pendingSync: false,
    );
  }
}
