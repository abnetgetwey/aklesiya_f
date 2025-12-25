import 'package:flutter/material.dart';
import '../../models/table_schema.dart';
import '../../services/database_service.dart';
import 'create_table_screen.dart';
import 'data_entry_screen.dart';
import 'table_view_screen.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final DatabaseService _dbService = DatabaseService();

    // Helper to show delete confirmation
    void _confirmDelete(String tableId, String tableName) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text("Delete Table?"),
          content: Text("Are you sure you want to delete '$tableName'? This will remove the table structure from the app."),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                _dbService.deleteTable(tableId);
              },
              child: const Text("Delete", style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Dashboard"),
        backgroundColor: Colors.blueAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CreateTableScreen()),
              );
            },
            tooltip: 'Create New Table',
          )
        ],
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
            return const Center(child: Text("No tables found. Create one!"));
          }

          final tables = snapshot.data!;

          return ListView.builder(
            itemCount: tables.length,
            itemBuilder: (context, index) {
              final table = tables[index];
              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  leading: const Icon(Icons.table_chart, color: Colors.blue),
                  title: Text(table.tableName, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("${table.fields.length} Columns"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // 1. Edit Table Structure (Purple)
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.purple),
                        tooltip: "Edit Table Columns",
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CreateTableScreen(existingSchema: table),
                            ),
                          );
                        },
                      ),
                      // 2. View Data (Blue)
                      IconButton(
                        icon: const Icon(Icons.visibility, color: Colors.blue),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => TableViewScreen(tableSchema: table),
                            ),
                          );
                        },
                      ),
                      // 3. Add Data (Green)
                      IconButton(
                        icon: const Icon(Icons.add_task, color: Colors.green),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DataEntryScreen(tableSchema: table),
                            ),
                          );
                        },
                      ),
                      // 4. DELETE TABLE (Red) - NEW
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        tooltip: "Delete Table",
                        onPressed: () {
                          _confirmDelete(table.id, table.tableName);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}