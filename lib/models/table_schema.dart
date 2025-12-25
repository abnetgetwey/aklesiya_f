
class TableSchema {
  final String id;
  final String tableName;
  final List<FieldSchema> fields;

  TableSchema({
    required this.id,
    required this.tableName,
    required this.fields,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toJson() {
    return {
      'tableName': tableName,
      'fields': fields.map((f) => f.toJson()).toList(),
    };
  }

  // Create object from Firestore
  factory TableSchema.fromJson(String id, Map<String, dynamic> json) {
    var fieldsList = (json['fields'] as List)
        .map((f) => FieldSchema.fromJson(f))
        .toList();

    return TableSchema(
      id: id,
      tableName: json['tableName'],
      fields: fieldsList,
    );
  }
}

class FieldSchema {
  final String id; // Unique ID for the field (e.g., 'field_123')
  final String label; // Display name (e.g., 'Expense Amount')
  final String dataType; // 'text', 'number', 'date'

  FieldSchema({
    required this.id,
    required this.label,
    required this.dataType,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'label': label,
      'dataType': dataType,
    };
  }

  factory FieldSchema.fromJson(Map<String, dynamic> json) {
    return FieldSchema(
      id: json['id'],
      label: json['label'],
      dataType: json['dataType'],
    );
  }
}