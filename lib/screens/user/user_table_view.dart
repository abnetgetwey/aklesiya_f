import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../models/table_schema.dart';
import '../../services/database_service.dart';

class UserTableView extends StatelessWidget {
  final TableSchema tableSchema;

  const UserTableView({super.key, required this.tableSchema});

  Future<void> _generatePdf(List<QueryDocumentSnapshot> rows) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            pw.Header(
              level: 0,
              child: pw.Text(
                tableSchema.tableName.toUpperCase(),
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.SizedBox(height: 20),

            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.black, width: 1),
              columnWidths: {
                for (var i = 0; i < tableSchema.fields.length; i++)
                  i: const pw.FlexColumnWidth(),
              },
              children: [
                // Header Row
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey300),
                  children: tableSchema.fields.map((field) {
                    return pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(
                        field.label,
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                        textAlign: pw.TextAlign.center,
                      ),
                    );
                  }).toList(),
                ),
                // Data Rows
                ...rows.map((rowDoc) {
                  var data = rowDoc.data() as Map<String, dynamic>;
                  return pw.TableRow(
                    children: tableSchema.fields.map((field) {
                      var value = data[field.label] ?? '';
                      return pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(
                          value.toString(),
                          textAlign: pw.TextAlign.center,
                        ),
                      );
                    }).toList(),
                  );
                }).toList(),
              ],
            ),
          ];
        },
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: '${tableSchema.tableName}_Report.pdf',
    );
  }

  @override
  Widget build(BuildContext context) {
    final DatabaseService _dbService = DatabaseService();

    return Scaffold(
      appBar: AppBar(
        title: Text(tableSchema.tableName),
        backgroundColor: Colors.greenAccent,
        iconTheme: const IconThemeData(color: Colors.white),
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
            return const Center(child: Text("No records found."));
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
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),

      // UPDATED FLOATING ACTION BUTTON
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.red,
        onPressed: () async {
          // 1. Show Loading Dialog
          if (context.mounted) {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (ctx) => const Center(child: CircularProgressIndicator()),
            );
          }

          try {
            // 2. Fetch Data using the new Service Method
            final querySnapshot = await _dbService.getDataForPdf(tableSchema.id);

            // 3. Close Loading
            if (context.mounted) Navigator.pop(context);

            // 4. Check if empty
            if (querySnapshot.docs.isEmpty) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("This table is empty! Nothing to export.")),
                );
              }
              return;
            }

            // 5. Generate PDF
            await _generatePdf(querySnapshot.docs);

          } catch (e) {
            // 6. Handle Errors
            if (context.mounted) {
              Navigator.pop(context); // Close loading if open
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text("Error Generating PDF"),
                  content: Text("Something went wrong: $e"),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text("OK"),
                    ),
                  ],
                ),
              );
            }
          }
        },
        child: const Icon(Icons.picture_as_pdf),
        tooltip: "Download PDF",
      ),
    );
  }
}