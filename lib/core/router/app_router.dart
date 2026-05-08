import 'package:flutter/material.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/widgets/route_guard.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/transactions/presentation/pages/send_money_page.dart';
import '../../features/transactions/presentation/pages/transaction_history_page.dart';
import '../../features/wallet/presentation/pages/home_page.dart';
import '../constants/route_names.dart';

class AppRouter {
  AppRouter._();

  static const String initialRoute = RouteNames.splash;

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RouteNames.splash:
        return MaterialPageRoute<void>(builder: (_) => const SplashPage());
      case RouteNames.login:
        return MaterialPageRoute<void>(
          builder: (_) =>
              const RouteGuard(requiresAuth: false, child: LoginPage()),
        );
      case RouteNames.register:
        return MaterialPageRoute<void>(
          builder: (_) =>
              const RouteGuard(requiresAuth: false, child: RegisterPage()),
        );
      case RouteNames.home:
        return MaterialPageRoute<void>(
          builder: (_) =>
              const RouteGuard(requiresAuth: true, child: HomePage()),
        );
      case RouteNames.sendMoney:
        return MaterialPageRoute<void>(
          builder: (_) =>
              const RouteGuard(requiresAuth: true, child: SendMoneyPage()),
        );
      case RouteNames.transactions:
        return MaterialPageRoute<void>(
          builder: (_) => const RouteGuard(
            requiresAuth: true,
            child: TransactionHistoryPage(),
          ),
        );
      case RouteNames.notifications:
        return MaterialPageRoute<void>(
          builder: (_) =>
              const RouteGuard(requiresAuth: true, child: NotificationsPage()),
        );
      default:
        return MaterialPageRoute<void>(builder: (_) => const SplashPage());
    }
  }
}
