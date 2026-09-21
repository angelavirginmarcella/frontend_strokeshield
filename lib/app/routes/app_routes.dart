part of 'app_pages.dart';

abstract class Routes {
  Routes._();
  static const SPLASH = _Paths.SPLASH;
  static const HOME = '/home';
  static const LOGIN = '/login';
  static const REGISTER = '/register';
  static const MAKANAN = '/makanan';
  static const HEALTHY_FOOD = '/healthy-food';
  static const DAILY_MENU = '/daily-menu'; // app_routes.dart
  static const UNHEALTHY_FOOD = '/unhealthy-food';
  static const LANDING_PAGE = '/landing-page';
  static const SCREENING = '/screening';
  static const SENAM = '/senam';
  static const GERAKAN = '/gerakan';
  static const DATA_MEDIS = '/data-medis';
  static const ACCOUNT = '/account';
  static const OTP = _Paths.OTP;
  static const HISTORY = _Paths.HISTORY;
  static const FORGOT_PASSWORD = _Paths.FORGOT_PASSWORD;
  static const BAR_CHART_HISTORY = _Paths.BAR_CHART_HISTORY;
  static const CHATBOT = _Paths.CHATBOT;
  static const INFO_WEBVIEW = _Paths.INFO_WEBVIEW;
  static const EXERCISE_HISTORY = _Paths.EXERCISE_HISTORY;
}

abstract class _Paths {
  static const SPLASH = '/splash';
  static const HOME = '/home';
  static const LOGIN = '/login';
  static const REGISTER = '/register';
  static const MAKANAN = '/makanan';
  static const HEALTHY_FOOD = '/healthy-food';
  static const DAILY_MENU = '/daily-menu'; // ← penting!
  static const UNHEALTHY_FOOD = '/unhealthy-food';
  static const LANDING_PAGE = '/landing-page';
  static const SCREENING = '/screening';
  static const SENAM = '/senam';
  static const GERAKAN = '/gerakan';
  static const DATA_MEDIS = '/data-medis';
  static const ACCOUNT = '/account';
  static const OTP = '/otp';
  static const HISTORY = '/history';
  static const FORGOT_PASSWORD = '/forgot-password';
  static const BAR_CHART_HISTORY = '/bar-chart-history';
  static const CHATBOT = '/chatbot';
  static const INFO_WEBVIEW = '/info-webview';
  static const EXERCISE_HISTORY = '/exercise-history';
}
