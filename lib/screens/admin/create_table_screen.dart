import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../models/table_schema.dart';
import '../../services/database_service.dart';

class CreateTableScreen extends StatefulWidget {
  final TableSchema? existingSchema; // If not null, we are editing

  const CreateTableScreen({super.key, this.existingSchema});

  @override
  State<CreateTableScreen> createState() => _CreateTableScreenState();
}

class _CreateTableScreenState extends State<CreateTableScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tableNameController = TextEditingController();
  final DatabaseService _dbService = DatabaseService();

  List<FieldSchema> _fields = [];
  bool isEditing = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingSchema != null) {
      isEditing = true;
      _tableNameController.text = widget.existingSchema!.tableName;
      _fields = List.from(widget.existingSchema!.fields); // Copy existing fields
    }
  }

  void _addField() {
    setState(() {
      _fields.add(FieldSchema(
        id: const Uuid().v4(),
        label: '',
        dataType: 'text',
      ));
    });
  }

  void _removeField(int index) {
    setState(() {
      _fields.removeAt(index);
    });
  }

  void _updateFieldLabel(int index, String value) {
    setState(() {
      _fields[index] = FieldSchema(
        id: _fields[index].id,
        label: value,
        dataType: _fields[index].dataType,
      );
    });
  }

  void _updateFieldType(int index, String value) {
    setState(() {
      _fields[index] = FieldSchema(
        id: _fields[index].id,
        label: _fields[index].label,
        dataType: value,
      );
    });
  }

  void _saveTable() async {
    if (_formKey.currentState!.validate()) {
      if (_fields.isEmpty) {
        _showErrorDialog("Please add at least one field.");
        return;
      }

      final schema = TableSchema(
        id: isEditing ? widget.existingSchema!.id : 'temp_id',
        tableName: _tableNameController.text.trim(),
        fields: _fields,
      );

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => const Center(child: CircularProgressIndicator()),
      );

      try {
        if (isEditing) {
          await _dbService.updateTableSchema(schema.id, schema);
        } else {
          await _dbService.createTableSchema(schema);
        }

        Navigator.of(context).pop();
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(isEditing ? "Table Updated!" : "Table Created!")),
        );
      } catch (e) {
        Navigator.of(context).pop();
        _showErrorDialog("Error: $e");
      }
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Something went wrong"),
        content: Text(message),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("OK"))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? "Edit Table" : "Create New Table")),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            TextFormField(
              controller: _tableNameController,
              decoration: const InputDecoration(
                labelText: 'Table Name',
                border: OutlineInputBorder(),
              ),
              validator: (value) => value!.isEmpty ? 'Enter a table name' : null,
            ),
            const SizedBox(height: 20),
            const Text("Columns / Fields", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),

            ...List.generate(_fields.length, (index) {
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: [
                      TextFormField(
                        initialValue: _fields[index].label,
                        decoration: const InputDecoration(labelText: 'Column Name'),
                        onChanged: (value) => _updateFieldLabel(index, value),
                        validator: (value) => value!.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Text("Type: "),
                          const SizedBox(width: 10),
                          DropdownButton<String>(
                            value: _fields[index].dataType,
                            items: const [
                              DropdownMenuItem(value: 'text', child: Text("Text")),
                              DropdownMenuItem(value: 'number', child: Text("Number")),
                              DropdownMenuItem(value: 'date', child: Text("Date")),
                            ],
                            onChanged: (value) {
                              if (value != null) _updateFieldType(index, value);
                            },
                          ),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _removeField(index),
                          )
                        ],
                      )
                    ],
                  ),
                ),
              );
            }),

            OutlinedButton.icon(
                onPressed: _addField,
                icon: const Icon(Icons.add),
                label: const Text("Add Column")
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _saveTable,
              child: Text(isEditing ? "Update Table" : "Create Table"),
            ),
          ],
        ),
      ),
    );
  }
}