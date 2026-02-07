import 'package:flutter/material.dart';
import '../../models/book_model.dart';
import '../../services/book_service.dart';

class BookDetailsScreen extends StatefulWidget {
  final Book book;
  const BookDetailsScreen({super.key, required this.book});

  @override
  State<BookDetailsScreen> createState() => _BookDetailsScreenState();
}

class _BookDetailsScreenState extends State<BookDetailsScreen> {
  final _bookService = BookService();
  bool _isReserving = false;

  void _reserve() async {
    setState(() => _isReserving = true);
    try {
      await _bookService.reserveBook(widget.book.id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Book Reserved Successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      setState(() => _isReserving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.book.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                height: 300,
                width: 200,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(color: Colors.black12, blurRadius: 10, offset: const Offset(0, 5)),
                  ],
                ),
                child: const Icon(Icons.book, size: 100, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 32),
            Text(widget.book.title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            Text('by ${widget.book.author}', style: TextStyle(fontSize: 18, color: Colors.grey.shade600)),
            const SizedBox(height: 24),
            Row(
              children: [
                _infoChip(Icons.category, widget.book.category),
                const SizedBox(width: 12),
                _infoChip(Icons.numbers, 'ISBN: ${widget.book.isbn}'),
              ],
            ),
            const SizedBox(height: 32),
            const Text('Availability', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              widget.book.availableCopies > 0
                  ? '${widget.book.availableCopies} copies available for issue'
                  : 'Currently Out of Stock',
              style: TextStyle(
                fontSize: 16,
                color: widget.book.availableCopies > 0 ? Colors.green : Colors.red,
              ),
            ),
            const SizedBox(height: 48),
            if (widget.book.availableCopies == 0)
              ElevatedButton(
                onPressed: _isReserving ? null : _reserve,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 60),
                  backgroundColor: const Color(0xFF1D546D),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isReserving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('RESERVE THIS BOOK', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.blue.shade700),
          const SizedBox(width: 8),
          Text(label, style: TextStyle(color: Colors.blue.shade700, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
