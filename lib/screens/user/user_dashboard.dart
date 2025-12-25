import 'package:flutter/material.dart';
import '../../models/table_schema.dart';
import '../../services/database_service.dart';
import 'user_table_view.dart';

class UserDashboard extends StatelessWidget {
  const UserDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final DatabaseService _dbService = DatabaseService();

    return Scaffold(
      appBar: AppBar(
        title: const Text("User Portal"),
        backgroundColor: Colors.green, // Green color to distinguish from Admin (Blue)
        automaticallyImplyLeading: false, // No back button on main user screen
      ),
      body: StreamBuilder<List<TableSchema>>(
        stream: _dbService.getTableSchemas(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No data available."));
          }

          final tables = snapshot.data!;

          return ListView.builder(
            itemCount: tables.length,
            itemBuilder: (context, index) {
              final table = tables[index];
              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  leading: const Icon(Icons.folder_open, color: Colors.green),
                  title: Text(table.tableName, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("View Records"),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    // Navigate to the Read-Only View
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => UserTableView(tableSchema: table),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}