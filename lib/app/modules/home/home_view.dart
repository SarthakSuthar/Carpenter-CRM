import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'home_controller.dart';

class HomeView extends GetView<HomeController> {
  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.simpleCurrency(decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(title: Text("Orders"), centerTitle: true, elevation: 0),

      // The "Add New" Button
      floatingActionButton: FloatingActionButton.extended(
        onPressed: controller.goToNewOrder,
        label: Text("New Order"),
        icon: Icon(Icons.add),
      ),

      body: Obx(() {
        if (controller.isLoading.value)
          return Center(child: CircularProgressIndicator());
        if (controller.orders.isEmpty)
          return Center(child: Text("No orders found"));

        return ListView.builder(
          padding: EdgeInsets.only(bottom: 80), // Space for FAB
          itemCount: controller.orders.length,
          itemBuilder: (context, index) {
            final order = controller.orders[index];

            // Native "Swipe to Delete" widget
            return Dismissible(
              key: Key(order.id.toString()),
              direction: DismissDirection.endToStart, // Swipe Right to Left
              background: Container(
                alignment: Alignment.centerRight,
                padding: EdgeInsets.only(right: 20),
                color: Colors.red,
                child: Icon(Icons.delete, color: Colors.white),
              ),
              confirmDismiss: (direction) async {
                return await Get.dialog(
                  AlertDialog(
                    title: Text("Delete Order?"),
                    content: Text("This cannot be undone."),
                    actions: [
                      TextButton(
                        onPressed: () => Get.back(result: false),
                        child: Text("Cancel"),
                      ),
                      TextButton(
                        onPressed: () => Get.back(result: true),
                        child: Text(
                          "Delete",
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                );
              },
              onDismissed: (direction) {
                controller.deleteOrder(order.id!);
                Get.snackbar(
                  "Deleted",
                  "Order removed",
                  snackPosition: SnackPosition.BOTTOM,
                );
              },
              child: Card(
                margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text("${index + 1}"),
                    backgroundColor: Colors.blue[100],
                  ),
                  title: Text(
                    order.customerName,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    "${order.items.length} items • ₹${order.grandTotal}",
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Edit Button
                      IconButton(
                        icon: Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => controller.editOrder(order),
                      ),
                      // Print Button
                      IconButton(
                        icon: Icon(Icons.print, color: Colors.grey),
                        onPressed: () => controller.printPdf(order),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
