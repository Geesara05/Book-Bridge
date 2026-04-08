import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/book.dart';

class BookService {
  static const String _baseUrl = 'https://openlibrary.org';

  /// Search books by query
  Future<List<Book>> searchBooks(String query, {int page = 1, int limit = 20}) async {
    final encodedQuery = Uri.encodeComponent(query);
    final url = '$_baseUrl/search.json?q=$encodedQuery&page=$page&limit=$limit';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final docs = data['docs'] as List;
        return docs.map((doc) => Book.fromSearchJson(doc)).toList();
      }
      throw Exception('Failed to search books: ${response.statusCode}');
    } catch (e) {
      throw Exception('Error searching books: $e');
    }
  }

  /// Get book details by key (e.g., /works/OL45883W)
  Future<BookDetail> getBookDetail(String key) async {
    final url = '$_baseUrl$key.json';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return BookDetail.fromJson(data);
      }
      throw Exception('Failed to get book details: ${response.statusCode}');
    } catch (e) {
      throw Exception('Error fetching book details: $e');
    }
  }

  /// Get trending/popular books
  Future<List<Book>> getTrendingBooks() async {
    const url = '$_baseUrl/trending/daily.json?limit=20';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final works = data['works'] as List;
        return works.map((work) {
          return Book(
            key: work['key'] ?? '',
            title: work['title'] ?? 'Unknown Title',
            authors: work['author_name'] != null
                ? List<String>.from(work['author_name'])
                : ['Unknown Author'],
            coverId: work['cover_i']?.toString(),
            firstPublishYear: work['first_publish_year'],
          );
        }).toList();
      }
      throw Exception('Failed to get trending books');
    } catch (e) {
      throw Exception('Error fetching trending books: $e');
    }
  }

  /// Get books by subject/category
  Future<List<Book>> getBooksBySubject(String subject, {int limit = 20}) async {
    final encodedSubject = Uri.encodeComponent(subject.toLowerCase());
    final url = '$_baseUrl/subjects/$encodedSubject.json?limit=$limit';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final works = data['works'] as List;
        return works.map((work) {
          return Book(
            key: work['key'] ?? '',
            title: work['title'] ?? 'Unknown Title',
            authors: work['authors'] != null
                ? List<String>.from(
                    (work['authors'] as List).map((a) => a['name'] ?? 'Unknown'))
                : ['Unknown Author'],
            coverId: work['cover_id']?.toString(),
            firstPublishYear: work['first_publish_year'],
          );
        }).toList();
      }
      throw Exception('Failed to get books by subject');
    } catch (e) {
      throw Exception('Error fetching books by subject: $e');
    }
  }

  /// Get book content for reading (from Open Library's full text)
  Future<BookContent?> getBookContent(String key) async {
    // Try to get editions with full text available
    final editionsUrl = '$_baseUrl$key/editions.json?limit=5';

    try {
      final response = await http.get(Uri.parse(editionsUrl));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final entries = data['entries'] as List;

        for (var edition in entries) {
          final ocaid = edition['ocaid'];
          if (ocaid != null) {
            // Try to get full text from Internet Archive
            final textUrl =
                'https://archive.org/stream/$ocaid/\$ocaid_djvu.txt';
            try {
              final textResponse = await http.get(Uri.parse(textUrl));
              if (textResponse.statusCode == 200 &&
                  textResponse.body.length > 100) {
                final content = textResponse.body;
                final chapters = _parseChapters(content);
                return BookContent(
                  title: edition['title'] ?? 'Unknown Title',
                  content: content,
                  chapters: chapters,
                );
              }
            } catch (_) {
              continue;
            }
          }
        }
      }
    } catch (e) {
      // Fall through to return null
    }
    return null;
  }

  List<BookChapter> _parseChapters(String content) {
    final chapters = <BookChapter>[];

    // Simple heuristic: split content into chunks for easier reading
    const chunkSize = 3000;
    int chapterNum = 1;

    for (int i = 0; i < content.length; i += chunkSize) {
      final end = (i + chunkSize < content.length) ? i + chunkSize : content.length;
      // Try to break at a paragraph boundary
      int breakPoint = end;
      if (end < content.length) {
        final nextNewline = content.indexOf('\n\n', end - 200);
        if (nextNewline != -1 && nextNewline < end + 200) {
          breakPoint = nextNewline;
        }
      }

      chapters.add(BookChapter(
        title: 'Section $chapterNum',
        content: content.substring(i, breakPoint).trim(),
      ));
      chapterNum++;
    }

    return chapters;
  }
}
