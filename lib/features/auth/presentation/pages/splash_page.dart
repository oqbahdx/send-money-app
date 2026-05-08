import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/route_names.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  static const _minimumSplashDuration = Duration(seconds: 3);
  late final DateTime _startedAt;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _startedAt = DateTime.now();
    context.read<AuthBloc>().add(const AuthCheckRequested());
  }

  Future<void> _navigateAfterMinimumDelay(String routeName) async {
    if (_navigated) {
      return;
    }

    final elapsed = DateTime.now().difference(_startedAt);
    final remaining = _minimumSplashDuration - elapsed;

    if (remaining > Duration.zero) {
      await Future<void>.delayed(remaining);
    }

    if (!mounted || _navigated) {
      return;
    }

    _navigated = true;
    Navigator.of(context).pushNamedAndRemoveUntil(routeName, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocListener<AuthBloc, AuthState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          if (state.status == AuthStatus.authenticated) {
            unawaited(_navigateAfterMinimumDelay(RouteNames.home));
          }
          if (state.status == AuthStatus.unauthenticated ||
              state.status == AuthStatus.failure) {
            unawaited(_navigateAfterMinimumDelay(RouteNames.login));
          }
        },
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.currency_exchange_rounded,
                color: AppColors.accent,
                size: 54.sp,
              ),
              SizedBox(height: 14.h),
              Text(
                'Send Money',
                style: TextStyle(
                  fontFamily: 'DMSans',
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 18.h),
              SizedBox(
                width: 24.w,
                height: 24.w,
                child: const CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
