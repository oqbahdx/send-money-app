import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/services/local_notification_service.dart';
import '../../../../core/services/signalr_service.dart';
import '../../../../core/utils/app_toast.dart';

import '../../../../core/utils/auth_token_store.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../bloc/wallet_bloc.dart';
import '../bloc/wallet_event.dart';
import '../bloc/wallet_state.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  SignalRService? _signalRService;

  @override
  void initState() {
    super.initState();
    context.read<WalletBloc>().add(const WalletRequested(forceRefresh: true));
    _initSignalR();
  }

  Future<void> _initSignalR() async {
    _signalRService = SignalRService(context.read<AuthTokenStore>());

    _signalRService!.onNewTransaction((notification) {
      if (mounted) {
        context.read<WalletBloc>().add(const WalletRequested(forceRefresh: true));
      }

      final authState = context.read<AuthBloc>().state;
      final currentPhone = authState.user?.phoneNumber;

      if (currentPhone != null) {
        LocalNotificationService().showMoneyReceivedNotification(
          transaction: notification,
          currentPhoneNumber: currentPhone,
        );
      }
    });

    await _signalRService!.connect();
  }

  @override
  void dispose() {
    _signalRService?.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(symbol: '\$');

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          'Wallet',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontFamily: 'DMSans',
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () =>
                Navigator.of(context).pushNamed(RouteNames.notifications),
            icon: const Icon(
              Icons.notifications_outlined,
              color: AppColors.textPrimary,
            ),
          ),
          IconButton(
            onPressed: () {
              context.read<AuthBloc>().add(const LogoutRequested());
              Navigator.of(context).pushNamedAndRemoveUntil(
                RouteNames.login,
                (route) => false,
              );
            },
            icon: const Icon(Icons.logout, color: AppColors.textPrimary),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          context.read<WalletBloc>().add(
            const WalletRequested(forceRefresh: true),
          );
        },
        child: BlocConsumer<WalletBloc, WalletState>(
          listener: (context, state) {
            if (state.status == WalletStatus.failure &&
                state.errorMessage != null) {
              AppToast.showError(state.errorMessage!);
            }
          },
          builder: (context, state) {
            final balance = state.balance;

            return ListView(
              padding: EdgeInsets.all(16.w),
              children: [
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Current Balance',
                        style: TextStyle(
                          fontFamily: 'DMSans',
                          fontSize: 14.sp,
                          color: AppColors.textMuted,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      if (state.status == WalletStatus.loading &&
                          balance == null)
                        const LinearProgressIndicator()
                      else
                        Text(
                          balance == null
                              ? '--'
                              : currencyFormatter.format(balance.balance),
                          style: TextStyle(
                            fontFamily: 'DMSans',
                            fontSize: 30.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      if (balance != null) ...[
                        SizedBox(height: 6.h),
                        Text(
                          'Updated ${DateFormat.yMMMd().add_jm().format(balance.updatedAt)}',
                          style: TextStyle(
                            fontFamily: 'DMSans',
                            fontSize: 12.sp,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                SizedBox(height: 16.h),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: Colors.white,
                      minimumSize: Size(double.infinity, 48.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    onPressed: () =>
                        Navigator.of(context).pushNamed(RouteNames.sendMoney),
                    icon: Icon(Icons.send, size: 18.sp),
                    label: Text(
                      'Send Money',
                      style: TextStyle(fontFamily: 'DMSans', fontSize: 15.sp),
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.border),
                      minimumSize: Size(double.infinity, 48.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    onPressed: () => Navigator.of(
                      context,
                    ).pushNamed(RouteNames.transactions),
                    icon: Icon(
                      Icons.history,
                      size: 18.sp,
                      color: AppColors.textPrimary,
                    ),
                    label: Text(
                      'Transaction History',
                      style: TextStyle(
                        fontFamily: 'DMSans',
                        fontSize: 15.sp,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}