import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/utils/app_toast.dart';
import '../../../../core/utils/input_validators.dart';
import '../../../../core/widgets/swift_primary_button.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    context.read<AuthBloc>().add(
      LoginSubmitted(
        phoneNumber: _phoneController.text.trim(),
        password: _passwordController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          'Login',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontFamily: 'DMSans',
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: BlocConsumer<AuthBloc, AuthState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          if (state.status == AuthStatus.authenticated) {
            Navigator.of(
              context,
            ).pushNamedAndRemoveUntil(RouteNames.home, (route) => false);
          }

          if (state.status == AuthStatus.failure &&
              state.errorMessage != null) {
            AppToast.showError(state.errorMessage!);
          }
        },
        builder: (context, state) {
          final isLoading = state.status == AuthStatus.loading;

          return SafeArea(
            child: ListView(
              padding: EdgeInsets.all(16.w),
              children: [
                Text(
                  'Welcome back',
                  style: TextStyle(
                    fontFamily: 'DMSans',
                    fontSize: 26.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'Use your phone number and password to continue.',
                  style: TextStyle(
                    fontFamily: 'DMSans',
                    fontSize: 14.sp,
                    color: AppColors.textMuted,
                  ),
                ),
                SizedBox(height: 24.h),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                        maxLength: 10,
                        buildCounter:
                            (
                              _, {
                              required int currentLength,
                              required bool isFocused,
                              required int? maxLength,
                            }) => null,
                        decoration: swiftInputDecoration(label: 'Phone Number'),
                        validator: InputValidators.phoneNumber,
                      ),
                      SizedBox(height: 12.h),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: swiftInputDecoration(label: 'Password'),
                        validator: (value) =>
                            InputValidators.minLength(value, 'Password', 6),
                      ),
                      SizedBox(height: 20.h),
                      SwiftPrimaryButton(
                        label: 'Login',
                        isLoading: isLoading,
                        onPressed: isLoading ? null : _submit,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 14.h),
                TextButton(
                  onPressed: isLoading
                      ? null
                      : () => Navigator.of(
                          context,
                        ).pushNamed(RouteNames.register),
                  child: Text(
                    'Create account',
                    style: TextStyle(
                      fontFamily: 'DMSans',
                      fontSize: 14.sp,
                      color: AppColors.accentBlue,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
