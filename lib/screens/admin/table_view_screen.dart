import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../models/table_schema.dart';
import '../../services/database_service.dart';
import 'data_entry_screen.dart';

class TableViewScreen extends StatelessWidget {
  final TableSchema tableSchema;

  const TableViewScreen({super.key, required this.tableSchema});

  @override
  Widget build(BuildContext context) {
    final DatabaseService _dbService = DatabaseService();

    return Scaffold(
      appBar: AppBar(
        title: Text(tableSchema.tableName),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: "Add New Row",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DataEntryScreen(tableSchema: tableSchema),
                ),
              );
            },
          )
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _dbService.getRows(tableSchema.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No data available yet."));
          }

          final rows = snapshot.data!.docs;

          return ListView.builder(
            itemCount: rows.length,
            itemBuilder: (context, index) {
              var data = rows[index].data() as Map<String, dynamic>;

              return Card(
                margin: const EdgeInsets.all(8.0),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Record #${index + 1}",
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey
                        ),
                      ),
                      const Divider(),

                      ...tableSchema.fields.map((field) {
                        final value = data[field.label] ?? 'N/A';
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 100,
                                child: Text(
                                  "${field.label}:",
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  value.toString(),
                                  style: const TextStyle(color: Colors.black87),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),

                      ButtonBar(
                        alignment: MainAxisAlignment.end,
                        children: [
                          // EDIT BUTTON
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.orange),
                            onPressed: () {
                              var rowData = rows[index].data() as Map<String, dynamic>;
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => DataEntryScreen(
                                    tableSchema: tableSchema,
                                    rowId: rows[index].id,
                                    initialData: rowData,
                                  ),
                                ),
                              );
                            },
                          ),
                          // DELETE BUTTON
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              _confirmDelete(context, rows[index].id, tableSchema.id);
                            },
                          )
                        ],
                      )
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

  void _confirmDelete(BuildContext context, String docId, String tableId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Record?"),
        content: const Text("Are you sure you want to delete this data?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              DatabaseService().deleteRow(tableId, docId);
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}