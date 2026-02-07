import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/book_model.dart';

class BookService {
  final String baseUrl = 'http://localhost:5000/api/books';
  final storage = const FlutterSecureStorage();

  Future<List<Book>> fetchBooks({String? keyword}) async {
    final token = await storage.read(key: 'token');
    final query = keyword != null ? '?keyword=$keyword' : '';
    final response = await http.get(
      Uri.parse('$baseUrl$query'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((b) => Book.fromJson(b)).toList();
    } else {
      throw Exception('Failed to load books');
    }
  }

  Future<void> reserveBook(String bookId) async {
    final token = await storage.read(key: 'token');
    final response = await http.post(
      Uri.parse('http://localhost:5000/api/circulation/reserve'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'bookId': bookId}),
    );

    if (response.statusCode != 200) {
      throw Exception(jsonDecode(response.body)['message']);
    }
  }
}
