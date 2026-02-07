import 'package:flutter/material.dart';
import '../../services/book_management_service.dart';
import '../../models/book_model.dart';

class ManageBooksScreen extends StatefulWidget {
  final Book? book; // If null, we are adding new book
  const ManageBooksScreen({super.key, this.book});

  @override
  State<ManageBooksScreen> createState() => _ManageBooksScreenState();
}

class _ManageBooksScreenState extends State<ManageBooksScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = BookManagementService();
  
  late TextEditingController _titleController;
  late TextEditingController _authorController;
  late TextEditingController _isbnController;
  late TextEditingController _categoryController;
  late TextEditingController _copiesController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.book?.title);
    _authorController = TextEditingController(text: widget.book?.author);
    _isbnController = TextEditingController(text: widget.book?.isbn);
    _categoryController = TextEditingController(text: widget.book?.category);
    _copiesController = TextEditingController(text: widget.book?.totalCopies.toString() ?? '1');
  }

  void _save() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        final data = {
          'title': _titleController.text,
          'author': _authorController.text,
          'isbn': _isbnController.text,
          'category': _categoryController.text,
          'totalCopies': int.parse(_copiesController.text),
        };

        if (widget.book == null) {
          await _service.createBook(data);
        } else {
          await _service.updateBook(widget.book!.id, data);
        }
        
        Navigator.pop(context, true);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.book == null ? 'Add New Book' : 'Edit Book')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Book Title', border: OutlineInputBorder()),
                validator: (val) => val!.isEmpty ? 'Field required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _authorController,
                decoration: const InputDecoration(labelText: 'Author', border: OutlineInputBorder()),
                validator: (val) => val!.isEmpty ? 'Field required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _isbnController,
                decoration: const InputDecoration(labelText: 'ISBN', border: OutlineInputBorder()),
                validator: (val) => val!.isEmpty ? 'Field required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _categoryController,
                decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                validator: (val) => val!.isEmpty ? 'Field required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _copiesController,
                decoration: const InputDecoration(labelText: 'Total Copies', border: OutlineInputBorder()),
                keyboardType: TextInputType.number,
                validator: (val) => int.tryParse(val!) == null ? 'Invalid number' : null,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isLoading ? null : _save,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: const Color(0xFF1D546D),
                  foregroundColor: Colors.white,
                ),
                child: _isLoading ? const CircularProgressIndicator() : const Text('SAVE BOOK'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
