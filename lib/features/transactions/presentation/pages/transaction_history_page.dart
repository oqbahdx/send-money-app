import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/app_toast.dart';
import '../bloc/transaction_bloc.dart';
import '../bloc/transaction_event.dart';
import '../bloc/transaction_state.dart';
import '../widgets/transaction_tile.dart';

class TransactionHistoryPage extends StatefulWidget {
  const TransactionHistoryPage({super.key});

  @override
  State<TransactionHistoryPage> createState() => _TransactionHistoryPageState();
}

class _TransactionHistoryPageState extends State<TransactionHistoryPage> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    context.read<TransactionBloc>().add(const TransactionHistoryRequested());
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) {
      return;
    }

    final thresholdReached =
        _scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200;

    if (thresholdReached) {
      context.read<TransactionBloc>().add(
        const TransactionHistoryLoadMoreRequested(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          'Transaction History',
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
            previous.errorMessage != current.errorMessage,
        listener: (context, state) {
          if (state.historyStatus == HistoryStatus.failure &&
              state.errorMessage != null) {
            AppToast.showError(state.errorMessage!);
          }
        },
        builder: (context, state) {
          if (state.historyStatus == HistoryStatus.loading &&
              state.transactions.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.transactions.isEmpty) {
            return RefreshIndicator(
              onRefresh: () async {
                context.read<TransactionBloc>().add(
                  const TransactionHistoryRequested(refresh: true),
                );
              },
              child: ListView(
                children: [
                  SizedBox(height: 120.h),
                  Center(
                    child: Text(
                      'No transactions found',
                      style: TextStyle(
                        fontFamily: 'DMSans',
                        fontSize: 15.sp,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<TransactionBloc>().add(
                const TransactionHistoryRequested(refresh: true),
              );
            },
            child: ListView.separated(
              controller: _scrollController,
              padding: EdgeInsets.all(16.w),
              itemCount: state.transactions.length + (state.hasMore ? 1 : 0),
              separatorBuilder: (_, index) => SizedBox(height: 10.h),
              itemBuilder: (context, index) {
                if (index >= state.transactions.length) {
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    child: const Center(child: CircularProgressIndicator()),
                  );
                }

                return TransactionTile(transaction: state.transactions[index]);
              },
            ),
          );
        },
      ),
    );
  }
}
