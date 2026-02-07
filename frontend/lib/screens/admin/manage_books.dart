import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart'; // for kIsWeb
import '../../models/book_model.dart';
import '../../services/book_service.dart';
import '../../services/book_management_service.dart';
import 'dart:html' as html;
import 'dart:typed_data';

class ManageBooksScreen extends StatefulWidget {
  const ManageBooksScreen({super.key});

  @override
  State<ManageBooksScreen> createState() => _ManageBooksScreenState();
}

class _ManageBooksScreenState extends State<ManageBooksScreen> {
  final _bookService = BookService();
  final _managementService = BookManagementService();
  List<Book> _books = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchBooks();
  }

  Future<void> _fetchBooks() async {
    try {
      final books = await _bookService.fetchBooks();
      setState(() {
        _books = books;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  // Pure Web Fallback for picking images
  Future<void> _pickImageWeb(Function(String url, bool uploading) updateState) async {
    final html.FileUploadInputElement input = html.FileUploadInputElement()..accept = 'image/*';
    input.click();

    input.onChange.listen((event) async {
      if (input.files!.isEmpty) return;
      final file = input.files![0];
      print('Selected file for web upload: ${file.name}, Size: ${file.size}');
      
      final reader = html.FileReader();
      updateState('', true); // Set uploading to true

      reader.readAsArrayBuffer(file);
      reader.onLoadEnd.listen((e) async {
        try {
          final Uint8List bytes = reader.result as Uint8List;
          print('File conversion to bytes complete. Starting upload...');
          
          final url = await _managementService.uploadImage(bytes, file.name);
          print('Web upload success. URL: $url');
          updateState(url, false);
        } catch (err) {
          print('Web upload logic error: $err');
          updateState('', false);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Upload error: $err'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      });
    });
  }

  Future<void> _deleteBook(String id) async {
    try {
      await _managementService.deleteBook(id);
      _fetchBooks();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Book deleted successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete book: $e')),
        );
      }
    }
  }

  void _showBookForm([Book? book]) {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController(text: book?.title ?? '');
    final authorController = TextEditingController(text: book?.author ?? '');
    final isbnController = TextEditingController(text: book?.isbn ?? '');
    final categoryController = TextEditingController(text: book?.category ?? '');
    final copiesController = TextEditingController(text: book?.totalCopies.toString() ?? '');
    
    String? _uploadedImageUrl = book?.coverImage;
    bool _isUploading = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(book == null ? 'Add New Book' : 'Edit Book'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: _isUploading ? null : () async {
                      if (kIsWeb) {
                        // Use pure web method to avoid MissingPluginException
                        await _pickImageWeb((url, uploading) {
                          setDialogState(() {
                            if (url.isNotEmpty) _uploadedImageUrl = url;
                            _isUploading = uploading;
                          });
                        });
                      } else {
                        // Standard mobile method
                        try {
                          FilePickerResult? result = await FilePicker.platform.pickFiles(
                            type: FileType.image,
                            allowMultiple: false,
                            withData: true,
                          );

                          if (result != null && result.files.isNotEmpty) {
                            final file = result.files.first;
                            setDialogState(() => _isUploading = true);
                            final url = await _managementService.uploadImage(file.bytes!, file.name);
                            setDialogState(() {
                              _uploadedImageUrl = url;
                              _isUploading = false;
                            });
                          }
                        } catch (e) {
                          setDialogState(() => _isUploading = false);
                        }
                      }
                    },
                    child: Container(
                      height: 150,
                      width: 120,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        border: Border.all(color: const Color(0xFF1D546D), width: 2),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (_uploadedImageUrl != null)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.network(
                                _uploadedImageUrl!,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: double.infinity,
                              ),
                            )
                          else
                            const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_a_photo, size: 40, color: Color(0xFF1D546D)),
                                SizedBox(height: 8),
                                Text('Add Image', style: TextStyle(fontSize: 12, color: Color(0xFF1D546D))),
                              ],
                            ),
                          if (_isUploading)
                            Container(
                              color: Colors.black26,
                              child: const CircularProgressIndicator(),
                            ),
                          // Edit overlay
                          if (_uploadedImageUrl != null && !_isUploading)
                            Positioned(
                              bottom: 0,
                              left: 0,
                              right: 0,
                              child: Container(
                                color: Colors.black54,
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: const Text(
                                  'Change',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.white, fontSize: 10),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const Text(
                    'Click the box above to upload a cover',
                    style: TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'Title'),
                    validator: (val) => val!.isEmpty ? 'Enter title' : null,
                  ),
                  TextFormField(
                    controller: authorController,
                    decoration: const InputDecoration(labelText: 'Author'),
                    validator: (val) {
                      if (val == null || val.isEmpty) return 'Enter author';
                      if (RegExp(r'\d').hasMatch(val)) {
                        return 'Please enter a valid name (make string)';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: isbnController,
                    decoration: const InputDecoration(labelText: 'ISBN'),
                    validator: (val) => val!.isEmpty ? 'Enter ISBN' : null,
                  ),
                  TextFormField(
                    controller: categoryController,
                    decoration: const InputDecoration(labelText: 'Category'),
                    validator: (val) {
                      if (val == null || val.isEmpty) return 'Enter category';
                      if (RegExp(r'\d').hasMatch(val)) {
                        return 'Please enter a valid category (text only)';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: copiesController,
                    decoration: const InputDecoration(labelText: 'Total Copies'),
                    keyboardType: TextInputType.number,
                    validator: (val) {
                      if (val == null || val.isEmpty) return 'Enter copies';
                      if (int.tryParse(val) == null) return 'Enter a valid number';
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: _isUploading ? null : () async {
                if (formKey.currentState!.validate()) {
                  if (_uploadedImageUrl == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please upload an image first')),
                    );
                    return;
                  }
                  final data = {
                    'title': titleController.text,
                    'author': authorController.text,
                    'isbn': isbnController.text,
                    'category': categoryController.text,
                    'coverImage': _uploadedImageUrl,
                    'totalCopies': int.parse(copiesController.text),
                    'availableCopies': int.parse(copiesController.text),
                  };

                  try {
                    if (book == null) {
                      await _managementService.createBook(data);
                    } else {
                      await _managementService.updateBook(book.id, data);
                    }
                    if (mounted) {
                      Navigator.pop(context);
                      _fetchBooks();
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error saving book: $e')),
                      );
                    }
                  }
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Books')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _books.isEmpty
              ? const Center(child: Text('No books found'))
              : ListView.builder(
                  itemCount: _books.length,
                  itemBuilder: (context, index) {
                    final book = _books[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        leading: Container(
                          width: 50,
                          height: 70,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: Image.network(
                              book.coverImage,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(Icons.book, color: Colors.grey),
                              loadingBuilder: (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return const Center(
                                  child: SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        title: Text(book.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${book.author} | ${book.category}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _showBookForm(book),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Delete Book'),
                                    content: const Text('Are you sure you want to delete this book?'),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('No')),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(context);
                                          _deleteBook(book.id);
                                        },
                                        child: const Text('Yes', style: TextStyle(color: Colors.red)),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showBookForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
