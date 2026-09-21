import 'package:get/get.dart';

import '../modules/ResetPassword_View.dart';
import '../modules/account/bindings/account_binding.dart';
import '../modules/account/views/account_view.dart';
import '../modules/bar_chart_history/bindings/bar_chart_history_binding.dart';
import '../modules/bar_chart_history/views/bar_chart_history_view.dart';
import '../modules/chatbot/bindings/chatbot_binding.dart';
import '../modules/chatbot/views/chatbot_view.dart';
import '../modules/home/views/info_webview.dart';
import '../modules/daily_menu/bindings/daily_menu_binding.dart';
import '../modules/daily_menu/views/daily_menu_view.dart';
import '../modules/data_medis/bindings/data_medis_binding.dart';
import '../modules/data_medis/views/data_medis_view.dart';
import '../modules/forgot_password_view.dart';
import '../modules/gerakan/bindings/gerakan_binding.dart';
import '../modules/gerakan/views/gerakan_view.dart';
import '../modules/healthy_food/bindings/healthy_food_binding.dart';
import '../modules/healthy_food/views/healthy_food_view.dart';
import '../modules/history/bindings/history_binding.dart';
import '../modules/history/views/history_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/landing_page/bindings/landing_page_binding.dart';
import '../modules/landing_page/views/landing_page_view.dart';
import '../modules/login/bindings/login_binding.dart';
import '../modules/login/views/login_view.dart';
import '../modules/makanan/bindings/makanan_binding.dart';
import '../modules/makanan/views/makanan_view.dart';
import '../modules/otp/bindings/otp_binding.dart';
import '../modules/otp/views/otp_view.dart';
import '../modules/register/bindings/register_binding.dart';
import '../modules/register/views/register_view.dart';
import '../modules/screening/bindings/screening_binding.dart';
import '../modules/screening/views/screening_view.dart';
import '../modules/senam/bindings/senam_binding.dart';
import '../modules/senam/views/senam_view.dart';
import '../modules/unhealthy_food/bindings/unhealthy_food_binding.dart';
import '../modules/unhealthy_food/views/unhealthy_food_view.dart';
import '../modules/exercise_history/bindings/exercise_history_binding.dart';
import '../modules/exercise_history/views/exercise_history_view.dart';
import '../modules/splash/bindings/splash_binding.dart';
import '../modules/splash/views/splash_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.SPLASH;

  static final routes = [
    GetPage(
      name: _Paths.SPLASH,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: _Paths.LANDING_PAGE,
      page: () => LandingPage(),
      binding: LandingPageBinding(),
    ),
    GetPage(
      name: _Paths.LOGIN,
      page: () => LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: _Paths.REGISTER,
      page: () => RegisterView(),
      binding: RegisterBinding(),
    ),
    GetPage(
      name: _Paths.HOME,
      page: () => HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: _Paths.MAKANAN,
      page: () => const MakananView(),
      binding: MakananBinding(),
    ),
    GetPage(
      name: _Paths.HEALTHY_FOOD,
      page: () => const HealthyFoodView(),
      binding: HealthyFoodBinding(),
    ),
    GetPage(
      name: '/forgot-password',
      page: () => ForgotPasswordView(),
    ),
    GetPage(
      name: '/reset-password',
      page: () => ResetPasswordView(),
    ),
    GetPage(
      name: _Paths.DAILY_MENU,
      page: () => const DailyMenuView(),
      binding: DailyMenuBinding(),
    ),
    GetPage(
      name: _Paths.UNHEALTHY_FOOD,
      page: () => const UnhealthyFoodView(),
      binding: UnhealthyFoodBinding(),
    ),
    GetPage(
      name: _Paths.SCREENING,
      page: () => const ScreeningView(),
      binding: ScreeningBinding(),
    ),
    GetPage(
      name: _Paths.SENAM,
      page: () => SenamView(),
      binding: SenamBinding(),
    ),
    GetPage(
      name: _Paths.GERAKAN,
      page: () => GerakanView(),
      binding: GerakanBinding(),
    ),
    GetPage(
      name: _Paths.DATA_MEDIS,
      page: () => const DataMedisView(),
      binding: DataMedisBinding(),
    ),
    GetPage(
      name: _Paths.ACCOUNT,
      page: () => AccountView(),
      binding: AccountBinding(),
    ),
    GetPage(
      name: _Paths.OTP,
      page: () => OtpView(),
      binding: OtpBinding(),
    ),
    GetPage(
      name: _Paths.HISTORY,
      page: () => HistoryView(),
      binding: HistoryBinding(),
    ),
    GetPage(
      name: _Paths.BAR_CHART_HISTORY,
      page: () => BarChartHistoryView(),
      binding: BarChartHistoryBinding(),
    ),
    GetPage(
      name: _Paths.CHATBOT,
      page: () => const ChatbotView(),
      binding: ChatbotBinding(),
    ),
    GetPage(
      name: _Paths.INFO_WEBVIEW,
      page: () => const InfoWebView(),
    ),
    GetPage(
      name: _Paths.EXERCISE_HISTORY,
      page: () => const ExerciseHistoryView(),
      binding: ExerciseHistoryBinding(),
    ),
  ];
}
