import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'core/constants/app_colors.dart';
import 'core/router/app_router.dart';
import 'core/services/local_notification_service.dart';
import 'core/services/signalr_service.dart';
import 'core/utils/app_navigator.dart';
import 'core/utils/auth_token_store.dart';
import 'di/injection_container.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_state.dart';
import 'features/notifications/presentation/cubit/notification_cubit.dart';
import 'features/transactions/presentation/bloc/transaction_bloc.dart';
import 'features/transactions/presentation/bloc/transaction_event.dart';
import 'features/wallet/presentation/bloc/wallet_bloc.dart';
import 'features/wallet/presentation/bloc/wallet_event.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();

  final localNotification = sl<LocalNotificationService>();
  await localNotification.initialize();
  await localNotification.requestPermissions();

  runApp(const SendMoneyApp());
}

class SendMoneyApp extends StatefulWidget {
  const SendMoneyApp({super.key});

  @override
  State<SendMoneyApp> createState() => _SendMoneyAppState();
}

class _SendMoneyAppState extends State<SendMoneyApp> {
  late final SignalRService _signalRService;
  late final LocalNotificationService _localNotificationService;
  late final AuthTokenStore _tokenStore;
  String? _currentPhoneNumber;

  @override
  void initState() {
    super.initState();
    _signalRService = sl<SignalRService>();
    _localNotificationService = sl<LocalNotificationService>();
    _tokenStore = sl<AuthTokenStore>();
    _loadUserInfo();
    _setupSignalR();
  }

  Future<void> _loadUserInfo() async {
    final phone = await _tokenStore.getPhoneNumber();
    final _ = await _tokenStore.getUserId();
    setState(() {
      _currentPhoneNumber = phone;
    });
  }

  void _setupSignalR() {
    _signalRService.onNewTransaction((notification) {
      final isReceived =
          _currentPhoneNumber == notification.receiverPhoneNumber;

      if (isReceived && _currentPhoneNumber != null) {
        _localNotificationService.showMoneyReceivedNotification(
          transaction: notification,
          currentPhoneNumber: _currentPhoneNumber!,
        );
      }

      context.read<WalletBloc>().add(const WalletRequested(forceRefresh: true));
      context.read<TransactionBloc>().add(const TransactionHistoryRequested());
    });
  }

  void _onAuthStateChanged(BuildContext context, AuthState state) {
    if (state.status == AuthStatus.authenticated) {
      final phone = state.user?.phoneNumber;
      final userId = state.user?.id;
      if (phone != null && phone.isNotEmpty) {
        setState(() {
          _currentPhoneNumber = phone;
        });
        _tokenStore.savePhoneNumber(phone);
        _tokenStore.saveUserId(userId ?? '');
        _signalRService.connect();
      }
    } else if (state.status == AuthStatus.unauthenticated) {
      setState(() {
        _currentPhoneNumber = null;
      });
      _signalRService.disconnect();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, child) {
        return MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>(create: (_) => sl<AuthBloc>()),
            BlocProvider<WalletBloc>(create: (_) => sl<WalletBloc>()),
            BlocProvider<TransactionBloc>(create: (_) => sl<TransactionBloc>()),
            BlocProvider<NotificationCubit>(
              create: (_) => sl<NotificationCubit>(),
            ),
          ],
          child: BlocListener<AuthBloc, AuthState>(
            listener: _onAuthStateChanged,
            child: MaterialApp(
              title: 'Send Money System',
              debugShowCheckedModeBanner: false,
              navigatorKey: sl<AppNavigator>().navigatorKey,
              theme: ThemeData(
                useMaterial3: true,
                scaffoldBackgroundColor: AppColors.background,
                appBarTheme: const AppBarTheme(
                  backgroundColor: AppColors.background,
                  foregroundColor: AppColors.textPrimary,
                  elevation: 0,
                  surfaceTintColor: Colors.transparent,
                ),
                colorScheme: ColorScheme.fromSeed(
                  seedColor: AppColors.accent,
                  brightness: Brightness.light,
                ),
              ),
              initialRoute: AppRouter.initialRoute,
              onGenerateRoute: AppRouter.onGenerateRoute,
            ),
          ),
        );
      },
    );
  }
}
