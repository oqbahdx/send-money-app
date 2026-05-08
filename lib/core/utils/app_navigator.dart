import 'package:flutter/material.dart';

class AppNavigator {
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  void pushNamedAndClear(String routeName) {
    final state = navigatorKey.currentState;
    if (state == null) {
      return;
    }

    state.pushNamedAndRemoveUntil(routeName, (_) => false);
  }
}
