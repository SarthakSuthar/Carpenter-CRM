import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import '../../data/models/app_model.dart';
import '../../data/services/pdf_service.dart';

class PdfViewerScreen extends StatelessWidget {
  final FullOrder order;

  const PdfViewerScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(order.customerName),
        backgroundColor: Colors.white,
        centerTitle: true,
      ),
      body: PdfPreview(
        // 1. Dynamic Build: Generates the PDF when opened
        build: (format) => PdfService().generateOrderPdf(order),

        // 2. Drive-like Features
        canChangeOrientation: false, // Keep it simple (Portrait)
        canChangePageFormat: false, // Lock to A4
        canDebug: false,

        // 3. Customize the toolbar actions
        // actions: [
        // You can add custom buttons here if needed,
        // but Print/Share are included by default.
        // ],

        // 4. Loading state
        loadingWidget: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 10),
              Text("Generating Invoice..."),
            ],
          ),
        ),
      ),
    );
  }
}
