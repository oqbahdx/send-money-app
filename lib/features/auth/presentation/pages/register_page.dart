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

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    context.read<AuthBloc>().add(
      RegisterSubmitted(
        fullName: _fullNameController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        email: _emailController.text.trim(),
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
          'Register',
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
          if (state.status == AuthStatus.registered) {
            AppToast.showSuccess('Registration successful. Please login.');
            Navigator.of(
              context,
            ).pushNamedAndRemoveUntil(RouteNames.login, (route) => false);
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
                  'Create your account',
                  style: TextStyle(
                    fontFamily: 'DMSans',
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'Register with your full name, phone number, and email.',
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
                        controller: _fullNameController,
                        decoration: swiftInputDecoration(label: 'Full Name'),
                        validator: (value) =>
                            InputValidators.minLength(value, 'Full name', 3),
                      ),
                      SizedBox(height: 12.h),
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
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: swiftInputDecoration(label: 'Email'),
                        validator: InputValidators.email,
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
                        label: 'Register',
                        isLoading: isLoading,
                        onPressed: isLoading ? null : _submit,
                      ),
                    ],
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
