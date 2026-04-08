class Book {
  final String key;
  final String title;
  final List<String> authors;
  final String? coverId;
  final int? firstPublishYear;
  final List<String>? subjects;
  final String? description;

  Book({
    required this.key,
    required this.title,
    required this.authors,
    this.coverId,
    this.firstPublishYear,
    this.subjects,
    this.description,
  });

  String? get coverUrl {
    if (coverId != null) {
      return 'https://covers.openlibrary.org/b/id/$coverId-L.jpg';
    }
    return null;
  }

  String? get coverUrlMedium {
    if (coverId != null) {
      return 'https://covers.openlibrary.org/b/id/$coverId-M.jpg';
    }
    return null;
  }

  factory Book.fromSearchJson(Map<String, dynamic> json) {
    return Book(
      key: json['key'] ?? '',
      title: json['title'] ?? 'Unknown Title',
      authors: json['author_name'] != null
          ? List<String>.from(json['author_name'])
          : ['Unknown Author'],
      coverId: json['cover_i']?.toString(),
      firstPublishYear: json['first_publish_year'],
      subjects: json['subject'] != null
          ? List<String>.from(json['subject'].take(5))
          : null,
    );
  }
}

class BookDetail {
  final String key;
  final String title;
  final String? description;
  final List<String>? subjects;
  final String? coverId;

  BookDetail({
    required this.key,
    required this.title,
    this.description,
    this.subjects,
    this.coverId,
  });

  factory BookDetail.fromJson(Map<String, dynamic> json) {
    String? desc;
    if (json['description'] is String) {
      desc = json['description'];
    } else if (json['description'] is Map) {
      desc = json['description']['value'];
    }

    List<String>? subjects;
    if (json['subjects'] != null) {
      subjects = List<String>.from(
        (json['subjects'] as List).map((s) => s is String ? s : s['name'] ?? ''),
      );
    }

    return BookDetail(
      key: json['key'] ?? '',
      title: json['title'] ?? 'Unknown Title',
      description: desc,
      subjects: subjects,
      coverId: json['covers']?.isNotEmpty == true
          ? json['covers'][0]?.toString()
          : null,
    );
  }
}

class BookContent {
  final String title;
  final String content;
  final List<BookChapter> chapters;

  BookContent({
    required this.title,
    required this.content,
    required this.chapters,
  });
}

class BookChapter {
  final String title;
  final String content;

  BookChapter({
    required this.title,
    required this.content,
  });
}
