import 'package:carpenter_crm/app/data/models/app_model.dart';
import 'package:carpenter_crm/app/modules/home/pdf_view_screen.dart';
import 'package:get/get.dart';
import '../../data/services/db_service.dart';
import '../../data/services/pdf_service.dart';
import 'package:printing/printing.dart';
import '../../routes/app_routes.dart';

class HomeController extends GetxController {
  var orders = <FullOrder>[].obs;
  var isLoading = true.obs;

  @override
  void onInit() {
    loadOrders();
    super.onInit();
  }

  void loadOrders() async {
    isLoading.value = true;
    orders.value = await DatabaseService.instance.getAllOrders();
    isLoading.value = false;
  }

  // --- Actions ---

  void goToNewOrder() async {
    // We wait for the result. If they saved, result will be true.
    var result = await Get.toNamed(Routes.orderForm);
    if (result == true) {
      loadOrders();
    }
  }

  Future<void> deleteOrder(int id) async {
    await DatabaseService.instance.deleteOrder(id);
    orders.removeWhere((o) => o.id == id);
  }

  // ✅ THIS IS THE FIX
  void editOrder(FullOrder order) async {
    // 1. 'await' pauses this function until the Order Form is closed
    var result = await Get.toNamed(Routes.orderForm, arguments: order);

    // 2. We check if the form sent back 'true' (meaning they clicked Save)
    if (result == true) {
      // 3. We force the list to reload from the database
      loadOrders();
      Get.snackbar(
        "Updated",
        "Order details refreshed successfully",
        snackPosition: SnackPosition.BOTTOM,
        duration: Duration(seconds: 1),
      );
    }
  }

  void printPdf(FullOrder order) async {
    // final pdfData = await PdfService().generateOrderPdf(order);
    // await Printing.layoutPdf(onLayout: (format) => pdfData);
    Get.to(() => PdfViewerScreen(order: order));
  }
}
