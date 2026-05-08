import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/app_toast.dart';
import '../../../../core/utils/input_validators.dart';
import '../../../../core/widgets/swift_primary_button.dart';
import '../../../wallet/presentation/bloc/wallet_bloc.dart';
import '../../../wallet/presentation/bloc/wallet_event.dart';
import '../bloc/transaction_bloc.dart';
import '../bloc/transaction_event.dart';
import '../bloc/transaction_state.dart';

class SendMoneyPage extends StatefulWidget {
  const SendMoneyPage({super.key});

  @override
  State<SendMoneyPage> createState() => _SendMoneyPageState();
}

class _SendMoneyPageState extends State<SendMoneyPage> {
  final _formKey = GlobalKey<FormState>();
  final _recipientController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _recipientController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final amount = double.parse(_amountController.text.trim());

    context.read<TransactionBloc>().add(
      SendMoneyRequested(
        recipient: _recipientController.text.trim(),
        amount: amount,
        note: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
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
          'Send Money',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontFamily: 'DMSans',
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: BlocConsumer<TransactionBloc, TransactionState>(
        listenWhen: (previous, current) =>
            previous.sendMoneyStatus != current.sendMoneyStatus,
        listener: (context, state) {
          if (state.sendMoneyStatus == SendMoneyStatus.success) {
            AppToast.showSuccess(
              state.sendMoneyMessage ?? 'Transfer successful',
            );
            context.read<WalletBloc>().add(
              const WalletRequested(forceRefresh: true),
            );
            context.read<TransactionBloc>().add(const SendMoneyStatusReset());
            Navigator.of(context).pop();
          }

          if (state.sendMoneyStatus == SendMoneyStatus.failure) {
            AppToast.showError(state.errorMessage ?? 'Transfer failed');
          }
        },
        builder: (context, state) {
          final isLoading = state.sendMoneyStatus == SendMoneyStatus.loading;

          return SafeArea(
            child: ListView(
              padding: EdgeInsets.all(16.w),
              children: [
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _recipientController,
                        decoration: swiftInputDecoration(label: 'Recipient'),
                        validator: (value) =>
                            InputValidators.required(value, 'Recipient'),
                      ),
                      SizedBox(height: 12.h),
                      TextFormField(
                        controller: _amountController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: swiftInputDecoration(label: 'Amount'),
                        validator: InputValidators.positiveAmount,
                      ),
                      SizedBox(height: 12.h),
                      TextFormField(
                        controller: _noteController,
                        maxLines: 3,
                        decoration: swiftInputDecoration(
                          label: 'Note (Optional)',
                        ),
                      ),
                      SizedBox(height: 20.h),
                      SwiftPrimaryButton(
                        label: 'Send',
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
