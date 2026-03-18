import 'package:carpenter_crm/app/data/models/app_model.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';

class PdfService {
  Future<Uint8List> generateOrderPdf(FullOrder order) async {
    final pdf = pw.Document();

    // 1. Formatting
    final currency = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '\u20B9', // Unicode for ₹
      decimalDigits: 2,
    );

    final dateFormat = DateFormat('dd MMM yyyy');

    String formatQty(double q) {
      return (q % 1 == 0) ? q.toInt().toString() : q.toString();
    }

    // 2. Load Assets
    Uint8List? imageBytes;
    pw.Font? fontRegular;
    pw.Font? fontBold;
    bool fontLoadError = false;

    try {
      try {
        final logoData = await rootBundle.load("assets/logo.png");
        imageBytes = logoData.buffer.asUint8List();
      } catch (_) {
        debugPrint("Logo not found");
      }

      final fontDataReg = await rootBundle.load(
        "assets/fonts/Roboto-Italic-VariableFont_wdth,wght.ttf",
      );
      final fontDataBold = await rootBundle.load(
        "assets/fonts/Roboto-VariableFont_wdth,wght.ttf",
      );

      fontRegular = pw.Font.ttf(fontDataReg);
      fontBold = pw.Font.ttf(fontDataBold);
    } catch (e) {
      debugPrint("FONT ERROR: $e");
      fontLoadError = true;
      fontRegular = pw.Font.courier();
      fontBold = pw.Font.courierBold();
    }

    // 3. Define Styles
    final styleRegular = pw.TextStyle(font: fontRegular, fontSize: 10);
    final styleBold = pw.TextStyle(font: fontBold, fontSize: 10);
    final styleTitle = pw.TextStyle(font: fontBold, fontSize: 18);
    final styleSubTitle = pw.TextStyle(font: fontBold, fontSize: 14);
    final styleMoney = pw.TextStyle(font: fontBold, fontSize: 10);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        theme: pw.ThemeData.withFont(base: fontRegular, bold: fontBold),
        build: (pw.Context context) {
          return pw.Container(
            decoration: pw.BoxDecoration(border: pw.Border.all(width: 1)),
            padding: const pw.EdgeInsets.all(16),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                if (fontLoadError)
                  pw.Container(
                    color: PdfColors.red100,
                    padding: const pw.EdgeInsets.all(5),
                    margin: const pw.EdgeInsets.only(bottom: 10),
                    child: pw.Text(
                      "ERROR: Fonts not loaded. Check pubspec.yaml. Rupee symbol will not show.",
                      style: pw.TextStyle(color: PdfColors.red),
                    ),
                  ),

                // --- HEADER ---
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text("To,", style: styleRegular),
                        pw.SizedBox(height: 4),
                        pw.Text(order.customerName, style: styleTitle),
                        pw.SizedBox(height: 10),
                        pw.Text(
                          "Date: ${dateFormat.format(DateTime.now())}",
                          style: styleRegular,
                        ),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Container(
                          width: 80,
                          height: 80,
                          margin: const pw.EdgeInsets.only(bottom: 8),
                          decoration: pw.BoxDecoration(
                            border: imageBytes == null
                                ? pw.Border.all(color: PdfColors.grey)
                                : null,
                          ),
                          child: imageBytes != null
                              ? pw.Image(pw.MemoryImage(imageBytes))
                              : pw.Center(
                                  child: pw.Text("LOGO", style: styleRegular),
                                ),
                        ),
                        pw.Text("SAGAR WOOD WORKS", style: styleSubTitle),
                        pw.Text("+91 9825278788", style: styleRegular),
                        pw.Text("Vadodara, Gujarat", style: styleRegular),
                      ],
                    ),
                  ],
                ),

                pw.SizedBox(height: 30),

                // --- TABLE ---
                pw.Table(
                  border: pw.TableBorder.all(color: PdfColors.black, width: 1),
                  columnWidths: {
                    0: const pw.FlexColumnWidth(4),
                    1: const pw.FlexColumnWidth(2),
                    2: const pw.FlexColumnWidth(2),
                    3: const pw.FlexColumnWidth(2),
                  },
                  children: [
                    pw.TableRow(
                      decoration: const pw.BoxDecoration(
                        color: PdfColors.grey200,
                      ),
                      children: [
                        _buildCell(
                          "Item Name",
                          style: styleBold,
                          align: pw.TextAlign.center,
                        ),
                        _buildCell(
                          "Qty",
                          style: styleBold,
                          align: pw.TextAlign.center,
                        ),
                        _buildCell(
                          "Rate",
                          style: styleBold,
                          align: pw.TextAlign.center,
                        ),
                        _buildCell(
                          "Amount",
                          style: styleBold,
                          align: pw.TextAlign.center,
                        ),
                      ],
                    ),
                    ...order.items.map((item) {
                      return pw.TableRow(
                        children: [
                          // Modified: Shows Name AND Size (Unit Details)
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(6),
                            child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                pw.Text(
                                  item.itemName ?? "Item",
                                  style: styleRegular,
                                ),
                                if (item.unitDetails.isNotEmpty)
                                  pw.Text(
                                    item.unitDetails,
                                    style: styleRegular.copyWith(
                                      fontSize: 9,
                                      color: PdfColors.grey700,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          _buildCell(
                            formatQty(item.quantity),
                            style: styleRegular,
                            align: pw.TextAlign.center,
                          ),
                          _buildCell(
                            currency.format(item.rate),
                            style: styleMoney,
                            align: pw.TextAlign.right,
                          ),
                          _buildCell(
                            currency.format(item.totalAmount),
                            style: styleMoney,
                            align: pw.TextAlign.right,
                          ),
                        ],
                      );
                    }),
                  ],
                ),

                // --- FOOTER ---
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Expanded(
                      flex: 7,
                      child: pw.Container(
                        decoration: pw.BoxDecoration(
                          border: pw.Border(
                            left: pw.BorderSide(),
                            bottom: pw.BorderSide(),
                            right: pw.BorderSide(),
                          ),
                        ),
                        padding: const pw.EdgeInsets.all(8),
                        height: 80,
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text("Notes:", style: styleBold),
                            pw.SizedBox(height: 4),
                            ...order.notes.map(
                              (n) => pw.Text("- $n", style: styleRegular),
                            ),
                          ],
                        ),
                      ),
                    ),
                    pw.Expanded(
                      flex: 3,
                      child: pw.Container(
                        height: 80,
                        decoration: pw.BoxDecoration(
                          border: pw.Border(
                            bottom: pw.BorderSide(),
                            right: pw.BorderSide(),
                          ),
                        ),
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Column(
                          mainAxisAlignment: pw.MainAxisAlignment.end,
                          crossAxisAlignment: pw.CrossAxisAlignment.end,
                          children: [
                            pw.Text("Total Amount", style: styleBold),
                            pw.SizedBox(height: 4),
                            pw.Text(
                              currency.format(order.grandTotal),
                              style: styleTitle,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                pw.Spacer(),
                pw.Center(
                  child: pw.Text(
                    "Thank you for your business!",
                    style: styleRegular.copyWith(color: PdfColors.grey600),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
    return pdf.save();
  }

  pw.Widget _buildCell(
    String text, {
    pw.TextStyle? style,
    pw.TextAlign align = pw.TextAlign.left,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(text, style: style, textAlign: align),
    );
  }
}
