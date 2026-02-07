import 'package:flutter/material.dart';
import '../../services/admin_service.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  // We can reuse AdminService or add a specific UserService
  final _adminService = AdminService(); 
  List<dynamic> _users = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    // For now, let's assume we have an endpoint or mock it
    // Realistically we'd add 'GET /api/admin/users' to the backend
    setState(() {
      _users = [
        {'name': 'Admin User', 'role': 'Admin', 'email': 'admin@lib.com'},
        {'name': 'John Librarian', 'role': 'Librarian', 'email': 'john@lib.com'},
        {'name': 'Alice Student', 'role': 'Student', 'email': 'alice@student.com'},
      ];
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('User Management')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _users.length,
              itemBuilder: (context, index) {
                final u = _users[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.person),
                    title: Text(u['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${u['role']} | ${u['email']}'),
                    trailing: const Icon(Icons.edit, size: 20),
                  ),
                );
              },
            ),
    );
  }
}
