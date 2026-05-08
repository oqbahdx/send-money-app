import 'dart:io';

class ApiConstants {
  ApiConstants._();

  static String get baseUrl {
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:5191/api';
    } else {
      return 'http://localhost:5191/api';
    }
  }

  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration sendTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 25);

  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String refreshToken = '/auth/refresh-token';
  static const String balance = '/Wallet/balance';
  static const String sendMoney = '/transactions/send-money';
  static const String transactions = '/transactions/history';
  static const String notifications = '/notifications';
}
