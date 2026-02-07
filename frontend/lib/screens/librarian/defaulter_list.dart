import 'package:flutter/material.dart';
import '../../services/admin_service.dart';

class DefaulterListScreen extends StatefulWidget {
  const DefaulterListScreen({super.key});

  @override
  State<DefaulterListScreen> createState() => _DefaulterListScreenState();
}

class _DefaulterListScreenState extends State<DefaulterListScreen> {
  final _adminService = AdminService();
  List<dynamic> _defaulters = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDefaulters();
  }

  Future<void> _loadDefaulters() async {
    try {
      final data = await _adminService.fetchDefaulters();
      setState(() {
        _defaulters = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Defaulter List')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _defaulters.isEmpty
              ? const Center(child: Text('No defaulters found'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _defaulters.length,
                  separatorBuilder: (context, index) => const Divider(),
                  itemBuilder: (context, index) {
                    final d = _defaulters[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.red.shade100,
                        child: Text(d['name'][0], style: const TextStyle(color: Colors.red)),
                      ),
                      title: Text(d['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('ID: ${d['studentID']} | Overdue: ${d['overdueCount']} books'),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text('Fine', style: TextStyle(fontSize: 10, color: Colors.grey)),
                          Text('\$${d['fines']}', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
