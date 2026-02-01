import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'order_form_controller.dart';

class OrderFormView extends GetView<OrderFormController> {
  InputDecoration _modernInput(String label, {IconData? icon, String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon != null
          ? Icon(icon, size: 20, color: Colors.blueGrey)
          : null,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.blue.shade700, width: 2),
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          controller.editingId == null ? "New Order" : "Edit Order",
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.black87),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        // Bind the scroll controller here
        controller: controller.scrollController,
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- 1. Customer Section ---
            Text(
              "CUSTOMER DETAILS",
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            SizedBox(height: 8),
            TextField(
              controller: controller.customerNameCtrl,
              decoration: _modernInput(
                "Customer Name",
                icon: Icons.person_outline,
              ),
            ),

            SizedBox(height: 24),

            // --- 2. Add Item Section ---
            Text(
              "ITEMS",
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            SizedBox(height: 8),
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Autocomplete<String>(
                    optionsBuilder: (TextEditingValue val) {
                      if (val.text == '') return const Iterable<String>.empty();
                      return controller.historicItems.where(
                        (opt) =>
                            opt.toLowerCase().contains(val.text.toLowerCase()),
                      );
                    },
                    onSelected: (selection) =>
                        controller.itemNameCtrl.text = selection,
                    fieldViewBuilder: (ctx, textCtrl, focusNode, onSubmitted) {
                      if (controller.itemNameCtrl.text != textCtrl.text)
                        textCtrl.text = controller.itemNameCtrl.text;
                      textCtrl.addListener(
                        () => controller.itemNameCtrl.text = textCtrl.text,
                      );

                      return TextField(
                        controller: textCtrl,
                        focusNode: focusNode,
                        decoration: _modernInput(
                          "Item Name",
                          icon: Icons.search,
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: controller.measurementCtrl,
                          decoration: _modernInput("Size", hint: "e.g. 30x4"),
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: controller.rateCtrl,
                          keyboardType: TextInputType.number,
                          decoration: _modernInput(
                            "Rate",
                            icon: Icons.attach_money,
                          ),
                        ),
                      ),
                      SizedBox(width: 10),
                      Container(
                        height: 50,
                        width: 50,
                        decoration: BoxDecoration(
                          color: Colors.blue.shade700,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: IconButton(
                          icon: Icon(Icons.add, color: Colors.white),
                          onPressed: controller.addItem,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(height: 16),

            // --- 3. Items List ---
            Obx(() {
              if (controller.addedItems.isEmpty) return SizedBox.shrink();
              return Column(
                children: List.generate(controller.addedItems.length, (index) {
                  final item = controller.addedItems[index];
                  return Container(
                    margin: EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: ListTile(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      title: Text(
                        item.itemName ?? "Item",
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        "${item.quantity} sq/ft  ×  ${item.rate}",
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "₹${item.totalAmount.toStringAsFixed(0)}",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.green[700],
                            ),
                          ),
                          SizedBox(width: 8),
                          IconButton(
                            icon: Icon(
                              Icons.remove_circle_outline,
                              color: Colors.red[300],
                            ),
                            onPressed: () => controller.removeItem(index),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              );
            }),

            SizedBox(height: 24),

            // --- 4. Notes Section ---
            Text(
              "NOTES",
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            SizedBox(height: 8),
            Container(
              padding: EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller.noteInputCtrl,
                      focusNode: controller.noteFocusNode, // Attached Node
                      decoration: InputDecoration(
                        hintText: "Add a note...",
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 16),
                      ),
                      onSubmitted: (_) => controller.addNote(),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.send, color: Colors.blue),
                    onPressed: controller.addNote,
                  ),
                ],
              ),
            ),
            SizedBox(height: 10),
            Obx(
              () => Wrap(
                spacing: 8,
                runSpacing: 4,
                children: controller.addedNotes.map((note) {
                  return Chip(
                    label: Text(note),
                    backgroundColor: Colors.blue.shade50,
                    labelStyle: TextStyle(color: Colors.blue.shade900),
                    deleteIcon: Icon(Icons.close, size: 18),
                    onDeleted: () => controller.removeNote(note),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    side: BorderSide.none,
                  );
                }).toList(),
              ),
            ),

            // Extra spacing to ensure notes are visible above the bottom sheet
            // when keyboard is open
            SizedBox(height: 150),
          ],
        ),
      ),

      // --- Bottom Total & Save Bar ---
      bottomSheet: Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: Offset(0, -5),
            ),
          ],
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "TOTAL",
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Obx(
                    () => Text(
                      "₹${controller.totalAmount.toStringAsFixed(2)}",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
              Spacer(),
              ElevatedButton(
                onPressed: controller.saveOrder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[800],
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
                child: Text(
                  "SAVE ORDER",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
