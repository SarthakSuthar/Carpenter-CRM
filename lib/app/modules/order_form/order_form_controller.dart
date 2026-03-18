import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/app_model.dart';
import '../../data/services/db_service.dart';

class OrderFormController extends GetxController {
  final int? editingId;

  // --- Text Controllers ---
  final customerNameCtrl = TextEditingController();
  final noteInputCtrl = TextEditingController();

  // Line Item Inputs
  final itemNameCtrl = TextEditingController();
  final measurementCtrl = TextEditingController();
  final unitCtrl = TextEditingController(text: "1");
  final rateCtrl = TextEditingController();

  // --- UI Helpers ---
  final ScrollController scrollController = ScrollController();
  final FocusNode noteFocusNode = FocusNode();

  // --- Observables ---
  var addedItems = <CartItem>[].obs;
  var addedNotes = <String>[].obs;

  // No historic items anymore (Auto-complete removed)

  // Track which item is being edited (-1 means no edit)
  var editingItemIndex = (-1).obs;

  // Computed Total
  double get totalAmount =>
      addedItems.fold(0.0, (sum, item) => sum + item.totalAmount);

  // Initialize
  OrderFormController() : editingId = (Get.arguments as FullOrder?)?.id;

  @override
  void onInit() {
    super.onInit();
    _checkEditMode();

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
    customerNameCtrl.dispose();
    noteInputCtrl.dispose();
    itemNameCtrl.dispose();
    measurementCtrl.dispose();
    unitCtrl.dispose();
    rateCtrl.dispose();
    scrollController.dispose();
    noteFocusNode.dispose();
    super.onClose();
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
    }
  }

  void removeNote(String note) {
    addedNotes.remove(note);
  }

  void cancelEdit() {
    editingItemIndex.value = -1;
    itemNameCtrl.clear();
    measurementCtrl.clear();
    unitCtrl.text = "1";
    rateCtrl.clear();
  }

  // --- Item Logic: EDIT ---
  void editItem(int index) {
    CartItem item = addedItems[index];
    editingItemIndex.value = index;

    // 1. Set Rate
    rateCtrl.text = item.rate % 1 == 0
        ? item.rate.toInt().toString()
        : item.rate.toString();

    // 2. Set Name (Clean name)
    itemNameCtrl.text = item.itemName ?? "";

    // 3. Parse Unit Details
    String details = item.unitDetails;
    String size = "";
    String unit = "1";

    if (details.isNotEmpty) {
      if (details.contains(" x ")) {
        List<String> parts = details.split(" x ");
        String potentialUnit = parts.last;
        if (double.tryParse(potentialUnit) != null) {
          unit = potentialUnit;
          details = details.substring(0, details.lastIndexOf(" x "));
        }
      } else if (details.trim().startsWith("x ")) {
        String potentialUnit = details.trim().substring(2);
        if (double.tryParse(potentialUnit) != null) {
          unit = potentialUnit;
          details = "";
        }
      }

      if (details.startsWith("(") && details.endsWith(")")) {
        size = details.substring(1, details.length - 1);
      }
    }

    measurementCtrl.text = size;
    unitCtrl.text = unit;
  }

  // --- Item Logic: ADD / UPDATE ---
  void addItem() {
    if (itemNameCtrl.text.isEmpty || rateCtrl.text.isEmpty) {
      Get.snackbar(
        "Missing Info",
        "Please fill Name and Rate",
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }

    double area = 1.0;
    String rawMeas = measurementCtrl.text.toLowerCase().replaceAll(' ', '');
    bool hasSize = rawMeas.isNotEmpty;

    if (hasSize) {
      if (rawMeas.contains('x')) {
        final parts = rawMeas.split('x');
        double length = double.tryParse(parts[0]) ?? 0.0;
        double width = (parts.length > 1)
            ? (double.tryParse(parts[1]) ?? 0.0)
            : 1.0;
        area = length * width;
      } else {
        area = double.tryParse(rawMeas) ?? 0.0;
      }
    }

    double units = double.tryParse(unitCtrl.text) ?? 1.0;
    double finalQuantity = hasSize ? (area * units) : units;
    final rate = double.tryParse(rateCtrl.text) ?? 0.0;

    String cleanName = itemNameCtrl.text.trim();

    String details = "";
    if (hasSize) {
      if (units != 1) {
        details = "($rawMeas) x ${unitCtrl.text}";
      } else {
        details = "($rawMeas)";
      }
    } else {
      if (units != 1) {
        details = "x ${unitCtrl.text}";
      }
    }

    final newItem = CartItem(
      itemId: 0,
      itemName: cleanName,
      unitDetails: details,
      quantity: finalQuantity,
      rate: rate,
    );

    if (editingItemIndex.value > -1) {
      addedItems[editingItemIndex.value] = newItem;
      editingItemIndex.value = -1;
    } else {
      addedItems.add(newItem);
    }

    itemNameCtrl.clear();
    measurementCtrl.clear();
    unitCtrl.text = "1";
    rateCtrl.clear();

    FocusManager.instance.primaryFocus?.unfocus();
  }

  void removeItem(int index) {
    if (index == editingItemIndex.value) {
      cancelEdit();
    }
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
      id: editingId,
      customerName: customerNameCtrl.text,
      notes: addedNotes,
      items: addedItems,
    );

    if (editingId == null) {
      await DatabaseService.instance.createOrder(fullOrder);
    } else {
      await DatabaseService.instance.updateOrder(fullOrder);
    }

    Get.back(result: true);
  }
}
