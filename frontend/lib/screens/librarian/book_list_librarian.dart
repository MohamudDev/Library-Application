import 'package:flutter/material.dart';
import '../../services/book_service.dart';
import '../../services/book_management_service.dart';
import '../../models/book_model.dart';
import 'manage_books.dart';

class BookListLibrarianScreen extends StatefulWidget {
  const BookListLibrarianScreen({super.key});

  @override
  State<BookListLibrarianScreen> createState() => _BookListLibrarianScreenState();
}

class _BookListLibrarianScreenState extends State<BookListLibrarianScreen> {
  final _bookService = BookService();
  final _manageService = BookManagementService();
  List<Book> _books = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  Future<void> _loadBooks() async {
    try {
      final books = await _bookService.fetchBooks();
      setState(() {
        _books = books;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _deleteBook(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Book?'),
        content: const Text('Are you sure you want to remove this book from the library?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _manageService.deleteBook(id);
        _loadBooks();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Inventory')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => const ManageBooksScreen()));
          if (result == true) _loadBooks();
        },
        backgroundColor: const Color(0xFF1D546D),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _books.length,
              itemBuilder: (context, index) {
                final book = _books[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.book),
                    title: Text(book.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${book.author} | ISBN: ${book.isbn}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () async {
                            final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => ManageBooksScreen(book: book)));
                            if (result == true) _loadBooks();
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteBook(book.id),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
