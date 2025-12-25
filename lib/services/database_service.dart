import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/table_schema.dart';

class DatabaseService {
  final FirebaseFirestore db = FirebaseFirestore.instance; // Removed underscore

  final String schemaCollection = 'table_schemas';

  // 1. CREATE SCHEMA
  Future<void> createTableSchema(TableSchema schema) async {
    try {
      await db.collection(schemaCollection).add(schema.toJson());
      print('Table created successfully!');
    } catch (e) {
      print('Error creating table: $e');
      rethrow;
    }
  }

  // 2. READ SCHEMAS
  Stream<List<TableSchema>> getTableSchemas() {
    return db
        .collection(schemaCollection)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => TableSchema.fromJson(doc.id, doc.data()))
        .toList());
  }

  // 3. UPDATE SCHEMA
  Future<void> updateTableSchema(String schemaId, TableSchema schema) async {
    try {
      await db.collection(schemaCollection).doc(schemaId).update(schema.toJson());
      print('Schema updated successfully');
    } catch (e) {
      print('Error updating schema: $e');
      rethrow;
    }
  }

  // 4. DELETE SCHEMA (Table)
  Future<void> deleteTable(String schemaId) async {
    try {
      await db.collection(schemaCollection).doc(schemaId).delete();
      print('Table deleted successfully');
    } catch (e) {
      print('Error deleting table: $e');
      rethrow;
    }
  }

  // 5. CREATE ROW
  Future<void> addDataRow(String tableId, Map<String, dynamic> data) async {
    try {
      await db
          .collection('table_data')
          .doc(tableId)
          .collection('rows')
          .add(data);
      print('Row added successfully');
    } catch (e) {
      print('Error adding row: $e');
      rethrow;
    }
  }

  // 6. READ ROWS
  Stream<QuerySnapshot> getRows(String tableId) {
    return db
        .collection('table_data')
        .doc(tableId)
        .collection('rows')
        .snapshots();
  }

  // 7. UPDATE ROW
  Future<void> updateRow(String tableId, String rowId, Map<String, dynamic> data) async {
    try {
      await db
          .collection('table_data')
          .doc(tableId)
          .collection('rows')
          .doc(rowId)
          .update(data);
      print('Row updated successfully');
    } catch (e) {
      print('Error updating row: $e');
      rethrow;
    }
  }
  Future<QuerySnapshot> getDataForPdf(String tableId) async {
    return await db
        .collection('table_data')
        .doc(tableId)
        .collection('rows')
        .get();
  }
  // 8. DELETE ROW
  Future<void> deleteRow(String tableId, String rowId) async {
    try {
      await db
          .collection('table_data')
          .doc(tableId)
          .collection('rows')
          .doc(rowId)
          .delete();
    } catch (e) {
      print('Error deleting row: $e');
    }
  }
}