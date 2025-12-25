import 'package:flutter/material.dart';
import '../../models/table_schema.dart';
import '../../services/database_service.dart';
import 'table_view_screen.dart';

class DataEntryScreen extends StatefulWidget {
  final TableSchema tableSchema;

  // NEW: Parameters for Edit Mode
  final String? rowId;
  final Map<String, dynamic>? initialData;

  const DataEntryScreen({
    super.key,
    required this.tableSchema,
    this.rowId,
    this.initialData
  });

  @override
  State<DataEntryScreen> createState() => _DataEntryScreenState();
}

class _DataEntryScreenState extends State<DataEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, dynamic> _formData = {};
  final DatabaseService _dbService = DatabaseService();

  // Map to hold controllers for each field (allows pre-filling)
  final Map<String, TextEditingController> _controllers = {};

  @override
  void initState() {
    super.initState();
    // Initialize controllers for all fields
    for (var field in widget.tableSchema.fields) {
      String initialValue = '';

      // If editing and data exists, set initial value
      if (widget.initialData != null && widget.initialData!.containsKey(field.label)) {
        initialValue = widget.initialData![field.label].toString();
      }

      _controllers[field.label] = TextEditingController(text: initialValue);
    }
  }

  @override
  void dispose() {
    // Clean up controllers
    _controllers.forEach((key, controller) => controller.dispose());
    super.dispose();
  }

  void _submitData() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => const Center(child: CircularProgressIndicator()),
      );

      Future<void> action;
      if (widget.rowId != null) {
        action = _dbService.updateRow(widget.tableSchema.id, widget.rowId!, _formData);
      } else {
        action = _dbService.addDataRow(widget.tableSchema.id, _formData);
      }

      action.then((_) {
        Navigator.of(context).pop();
        Navigator.of(context).pop();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.rowId != null ? "Updated!" : "Added!")),
        );
      }).catchError((error) {
        Navigator.of(context).pop();
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(title: const Text("Error"), content: Text(error.toString())),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isEditing = widget.rowId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text("${isEditing ? 'Edit' : 'Add to'} ${widget.tableSchema.tableName}"),
        actions: [
          IconButton(
            icon: const Icon(Icons.list),
            tooltip: "View Records",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TableViewScreen(tableSchema: widget.tableSchema),
                ),
              );
            },
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            ...widget.tableSchema.fields.map((field) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 15.0),
                child: TextFormField(
                  controller: _controllers[field.label], // Bind controller
                  decoration: InputDecoration(
                    labelText: field.label,
                    border: const OutlineInputBorder(),
                  ),
                  keyboardType: field.dataType == 'number'
                      ? TextInputType.number
                      : TextInputType.text,
                  validator: (value) => value!.isEmpty ? 'Required' : null,
                  onSaved: (value) {
                    if (field.dataType == 'number') {
                      _formData[field.label] = num.tryParse(value!);
                    } else {
                      _formData[field.label] = value;
                    }
                  },
                ),
              );
            }).toList(),

            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submitData,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                backgroundColor: isEditing ? Colors.orangeAccent : null,
              ),
              child: Text(isEditing ? "Update Record" : "Save Data", style: const TextStyle(fontSize: 18)),
            )
          ],
        ),
      ),
    );
  }
}