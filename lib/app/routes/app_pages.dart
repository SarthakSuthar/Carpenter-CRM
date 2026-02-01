import 'package:carpenter_crm/app/modules/home/home_binding.dart';
import 'package:carpenter_crm/app/modules/order_form/order_form_binding.dart';
import 'package:get/get.dart';
import '../modules/splash/splash_view.dart';
import '../modules/home/home_view.dart';
import '../modules/order_form/order_form_view.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(name: Routes.splash, page: () => SplashView()),
    GetPage(name: Routes.home, page: () => HomeView(), binding: HomeBinding()),
    GetPage(
      name: Routes.orderForm,
      page: () => OrderFormView(),
      binding: OrderFormBinding(),
    ),
  ];
}
