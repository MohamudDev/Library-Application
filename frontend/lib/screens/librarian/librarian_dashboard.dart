import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/librarian_service.dart';
import 'book_list_librarian.dart';
import 'defaulter_list.dart';

class LibrarianDashboard extends StatefulWidget {
  const LibrarianDashboard({super.key});

  @override
  State<LibrarianDashboard> createState() => _LibrarianDashboardState();
}

class _LibrarianDashboardState extends State<LibrarianDashboard> {
  final _librarianService = LibrarianService();
  final _userIdController = TextEditingController();
  final _bookIdController = TextEditingController();

  void _processAction(bool isIssue) async {
    try {
      if (isIssue) {
        await _librarianService.issueBook(_userIdController.text, _bookIdController.text);
      } else {
        await _librarianService.returnBook(_userIdController.text, _bookIdController.text);
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Book ${isIssue ? "Issued" : "Returned"} Successfully')),
      );
      _userIdController.clear();
      _bookIdController.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Librarian Panel'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Provider.of<AuthProvider>(context, listen: false).logout();
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Circulation Desk',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1D546D)),
            ),
            const SizedBox(height: 32),
            TextField(
              controller: _userIdController,
              decoration: const InputDecoration(
                labelText: 'User ID (or Student ID)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _bookIdController,
              decoration: const InputDecoration(
                labelText: 'Book ID (or ISBN)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.book),
              ),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _processAction(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1D546D),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('ISSUE BOOK'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _processAction(false),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange.shade800,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('RETURN BOOK'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 48),
            _actionTile(
              Icons.inventory,
              'Manage Inventory',
              'Add, Edit or Remove library books',
              () => Navigator.push(context, MaterialPageRoute(builder: (context) => const BookListLibrarianScreen())),
            ),
            _actionTile(
              Icons.warning,
              'Defaulter List',
              'View students with overdue books',
              () => Navigator.push(context, MaterialPageRoute(builder: (context) => const DefaulterListScreen())),
            ),
            _actionTile(
              Icons.qr_code_scanner,
              'Scan QR Code',
              'Quickly scan student ID for check-in',
              () {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionTile(IconData icon, String title, String subtitle, VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF1D546D)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        onTap: onTap,
      ),
    );
  }
}
