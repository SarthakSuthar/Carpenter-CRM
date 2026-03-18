import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'order_form_controller.dart';

class OrderFormView extends GetView<OrderFormController> {
  const OrderFormView({super.key});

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
      body: SafeArea(
        child: SingleChildScrollView(
          controller: controller.scrollController,
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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

              Obx(
                () => Text(
                  controller.editingItemIndex.value == -1
                      ? "ADD ITEM"
                      : "EDIT ITEM",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: controller.editingItemIndex.value == -1
                        ? Colors.grey
                        : Colors.blue,
                  ),
                ),
              ),
              SizedBox(height: 8),

              Obx(
                () => Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: controller.editingItemIndex.value != -1
                        ? Border.all(
                            color: Colors.blue.withOpacity(0.5),
                            width: 1.5,
                          )
                        : null,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Changed to Standard TextField (No Autocomplete)
                      TextField(
                        controller: controller.itemNameCtrl,
                        decoration: _modernInput(
                          "Item Name",
                          icon: Icons.shopping_bag_outlined,
                        ),
                      ),

                      SizedBox(height: 12),

                      TextField(
                        controller: controller.unitCtrl,
                        keyboardType: TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: _modernInput("Quantity (Nos)", hint: "1"),
                      ),

                      SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextField(
                              controller: controller.measurementCtrl,
                              decoration: _modernInput(
                                "Size (Opt.)",
                                hint: "30x4",
                              ),
                            ),
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            flex: 2,
                            child: TextField(
                              controller: controller.rateCtrl,
                              keyboardType: TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: _modernInput(
                                "Rate",
                                icon: Icons.attach_money,
                              ),
                            ),
                          ),
                          SizedBox(width: 8),

                          if (controller.editingItemIndex.value != -1) ...[
                            Container(
                              height: 50,
                              width: 50,
                              decoration: BoxDecoration(
                                color: Colors.red.shade100,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: IconButton(
                                icon: Icon(Icons.close, color: Colors.red),
                                onPressed: controller.cancelEdit,
                              ),
                            ),
                            SizedBox(width: 8),
                          ],

                          Container(
                            height: 50,
                            width: 50,
                            decoration: BoxDecoration(
                              color: controller.editingItemIndex.value == -1
                                  ? Colors.blue.shade700
                                  : Colors.green.shade600,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: IconButton(
                              icon: Icon(
                                controller.editingItemIndex.value == -1
                                    ? Icons.add
                                    : Icons.check,
                                color: Colors.white,
                              ),
                              onPressed: controller.addItem,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 16),

              Obx(() {
                if (controller.addedItems.isEmpty) return SizedBox.shrink();
                return Column(
                  children: List.generate(controller.addedItems.length, (
                    index,
                  ) {
                    final item = controller.addedItems[index];
                    final isEditing =
                        controller.editingItemIndex.value == index;

                    return GestureDetector(
                      onTap: () => controller.editItem(index),
                      child: Container(
                        margin: EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: isEditing ? Colors.blue.shade50 : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isEditing
                                ? Colors.blue.shade300
                                : Colors.grey.shade200,
                            width: isEditing ? 1.5 : 1,
                          ),
                        ),
                        child: ListTile(
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          title: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.itemName ?? "Item",
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              // Display SIZE info here
                              if (item.unitDetails.isNotEmpty)
                                Text(
                                  item.unitDetails,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.blueGrey,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                            ],
                          ),
                          subtitle: Text(
                            "${item.quantity % 1 == 0 ? item.quantity.toInt() : item.quantity.toStringAsFixed(2)} sq/ft  ×  ${item.rate}",
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                "₹${item.totalAmount.toStringAsFixed(2)}",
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
                      ),
                    );
                  }),
                );
              }),

              SizedBox(height: 24),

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
                        focusNode: controller.noteFocusNode,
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

              SizedBox(height: 150),
            ],
          ),
        ),
      ),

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
