import 'package:carpenter_crm/app/data/models/app_model.dart'; // Check path
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/services/db_service.dart';

class OrderFormController extends GetxController {
  final int? editingId;

  // Text Controllers
  final customerNameCtrl = TextEditingController();
  final noteInputCtrl = TextEditingController();

  // Line Item Inputs
  final itemNameCtrl = TextEditingController();
  final measurementCtrl = TextEditingController();
  final rateCtrl = TextEditingController();

  // UI Helpers (For scrolling to notes)
  final ScrollController scrollController = ScrollController();
  final FocusNode noteFocusNode = FocusNode();

  // Observable Data
  var addedItems = <CartItem>[].obs;
  var addedNotes = <String>[].obs;
  var historicItems = <String>[].obs;

  // Computed Total
  double get totalAmount =>
      addedItems.fold(0, (sum, item) => sum + item.totalAmount);

  // Initialize with ID from arguments
  OrderFormController() : editingId = (Get.arguments as FullOrder?)?.id;

  @override
  void onInit() {
    super.onInit();
    _loadHistory();
    _checkEditMode();

    // Auto-scroll when Notes field gets focus
    noteFocusNode.addListener(() {
      if (noteFocusNode.hasFocus) {
        Future.delayed(Duration(milliseconds: 300), () {
          if (scrollController.hasClients) {
            scrollController.animateTo(
              scrollController.position.maxScrollExtent,
              duration: Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        });
      }
    });
  }

  @override
  void onClose() {
    // Clean up
    customerNameCtrl.dispose();
    noteInputCtrl.dispose();
    itemNameCtrl.dispose();
    measurementCtrl.dispose();
    rateCtrl.dispose();
    scrollController.dispose();
    noteFocusNode.dispose();
    super.onClose();
  }

  void _loadHistory() async {
    final items = await DatabaseService.instance.getItems();
    historicItems.value = items.map((e) => e.name).toSet().toList();
  }

  void _checkEditMode() {
    final FullOrder? order = Get.arguments;
    if (order != null) {
      customerNameCtrl.text = order.customerName;
      addedNotes.value = List.from(order.notes);
      addedItems.value = List.from(order.items);
    }
  }

  // --- Note Logic ---
  void addNote() {
    final text = noteInputCtrl.text.trim();
    if (text.isNotEmpty) {
      addedNotes.add(text);
      noteInputCtrl.clear();
      // Keep focus to add another note easily, or unfocus to hide keyboard
      // noteFocusNode.requestFocus();
    }
  }

  void removeNote(String note) {
    addedNotes.remove(note);
  }

  // --- Item Logic ---
  void addItem() {
    if (itemNameCtrl.text.isEmpty ||
        measurementCtrl.text.isEmpty ||
        rateCtrl.text.isEmpty) {
      Get.snackbar(
        "Missing Info",
        "Please fill Name, Measure, and Rate",
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }

    // 1. Parse Measurement (e.g., "30x4" -> 120)
    double calculatedQty = 0;
    String rawMeas = measurementCtrl.text.toLowerCase().replaceAll(' ', '');

    if (rawMeas.contains('x')) {
      final parts = rawMeas.split('x');
      double length = double.tryParse(parts[0]) ?? 0;
      double width = (parts.length > 1) ? (double.tryParse(parts[1]) ?? 0) : 1;
      calculatedQty = length * width;
    } else {
      calculatedQty = double.tryParse(rawMeas) ?? 0;
    }

    final rate = double.tryParse(rateCtrl.text) ?? 0;

    // 2. Add to list
    String displayName = itemNameCtrl.text;
    if (rawMeas.contains('x')) {
      displayName = "$displayName ($rawMeas)";
    }

    final newItem = CartItem(
      itemId: 0,
      itemName: displayName,
      quantity: calculatedQty.toInt(),
      rate: rate,
    );

    addedItems.add(newItem);

    itemNameCtrl.clear();
    measurementCtrl.clear();
    rateCtrl.clear();
  }

  void removeItem(int index) {
    addedItems.removeAt(index);
  }

  Future<void> saveOrder() async {
    if (customerNameCtrl.text.isEmpty) {
      Get.snackbar("Required", "Please enter Customer Name");
      return;
    }
    if (addedItems.isEmpty) {
      Get.snackbar("Empty Cart", "Please add at least one item");
      return;
    }

    final fullOrder = FullOrder(
      id: editingId, // Essential for Update
      customerName: customerNameCtrl.text,
      notes: addedNotes,
      items: addedItems,
    );

    if (editingId == null) {
      await DatabaseService.instance.createOrder(fullOrder);
    } else {
      await DatabaseService.instance.updateOrder(fullOrder);
    }

    // Pass 'true' back so Home Screen knows to refresh
    Get.back(result: true);
  }
}
