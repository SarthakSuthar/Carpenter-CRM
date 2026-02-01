import 'package:get/get.dart';
import 'home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    // lazyPut means the controller is created only when the View is built.
    // If the user navigates away, GetX automatically deletes the controller from memory.
    Get.lazyPut<HomeController>(() => HomeController());
  }
}
