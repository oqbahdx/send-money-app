import 'package:flutter/material.dart';

import '../../../../core/constants/route_names.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../di/injection_container.dart';
import '../../domain/usecases/check_auth_usecase.dart';

class RouteGuard extends StatefulWidget {
  const RouteGuard({
    super.key,
    required this.child,
    required this.requiresAuth,
  });

  final Widget child;
  final bool requiresAuth;

  @override
  State<RouteGuard> createState() => _RouteGuardState();
}

class _RouteGuardState extends State<RouteGuard> {
  bool _isChecking = true;

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final result = await sl<CheckAuthUseCase>()(const NoParams());
    final isAuthenticated = result.isSuccess && result.data == true;

    if (!mounted) {
      return;
    }

    if (widget.requiresAuth && !isAuthenticated) {
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(RouteNames.login, (route) => false);
      return;
    }

    if (!widget.requiresAuth && isAuthenticated) {
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(RouteNames.home, (route) => false);
      return;
    }

    setState(() {
      _isChecking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isChecking) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return widget.child;
  }
}
