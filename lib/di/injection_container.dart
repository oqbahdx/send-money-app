import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/network/api_client.dart';
import '../core/services/local_notification_service.dart';
import '../core/services/signalr_service.dart';
import '../core/utils/app_navigator.dart';
import '../core/utils/auth_token_store.dart';
import '../features/auth/data/datasources/auth_local_data_source.dart';
import '../features/auth/data/datasources/auth_remote_data_source.dart';
import '../features/auth/data/repositories/auth_repository_impl.dart';
import '../features/auth/domain/repositories/auth_repository.dart';
import '../features/auth/domain/usecases/check_auth_usecase.dart';
import '../features/auth/domain/usecases/login_usecase.dart';
import '../features/auth/domain/usecases/logout_usecase.dart';
import '../features/auth/domain/usecases/register_usecase.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/notifications/data/datasources/notification_remote_data_source.dart';
import '../features/notifications/data/repositories/notification_repository_impl.dart';
import '../features/notifications/domain/repositories/notification_repository.dart';
import '../features/notifications/domain/usecases/get_notifications_usecase.dart';
import '../features/notifications/presentation/cubit/notification_cubit.dart';
import '../features/transactions/data/datasources/transaction_remote_data_source.dart';
import '../features/transactions/data/repositories/transaction_repository_impl.dart';
import '../features/transactions/domain/repositories/transaction_repository.dart';
import '../features/transactions/domain/usecases/get_transaction_history_usecase.dart';
import '../features/transactions/domain/usecases/send_money_usecase.dart';
import '../features/transactions/presentation/bloc/transaction_bloc.dart';
import '../features/wallet/data/datasources/wallet_local_data_source.dart';
import '../features/wallet/data/datasources/wallet_remote_data_source.dart';
import '../features/wallet/data/repositories/wallet_repository_impl.dart';
import '../features/wallet/domain/repositories/wallet_repository.dart';
import '../features/wallet/domain/usecases/get_balance_usecase.dart';
import '../features/wallet/presentation/bloc/wallet_bloc.dart';

final sl = GetIt.instance;

Future<void> configureDependencies() async {
  sl.registerLazySingleton<AppNavigator>(AppNavigator.new);

  sl.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(),
  );

  final prefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => prefs);

  sl.registerLazySingleton<AuthTokenStore>(
    () => AuthTokenStore(sl<FlutterSecureStorage>()),
  );

  sl.registerLazySingleton<ApiClient>(
    () => ApiClient(
      tokenStore: sl<AuthTokenStore>(),
      appNavigator: sl<AppNavigator>(),
    ),
  );

  sl.registerLazySingleton<SignalRService>(
    () => SignalRService(sl<AuthTokenStore>()),
  );

  sl.registerLazySingleton<LocalNotificationService>(
    () => LocalNotificationService(),
  );

  _registerAuth();
  _registerWallet();
  _registerTransactions();
  _registerNotifications();
}

void _registerAuth() {
  sl
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(sl<ApiClient>()),
    )
    ..registerLazySingleton<AuthLocalDataSource>(
      () => AuthLocalDataSourceImpl(sl<AuthTokenStore>()),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(
        remoteDataSource: sl<AuthRemoteDataSource>(),
        localDataSource: sl<AuthLocalDataSource>(),
      ),
    )
    ..registerLazySingleton<CheckAuthUseCase>(
      () => CheckAuthUseCase(sl<AuthRepository>()),
    )
    ..registerLazySingleton<LoginUseCase>(
      () => LoginUseCase(sl<AuthRepository>()),
    )
    ..registerLazySingleton<RegisterUseCase>(
      () => RegisterUseCase(sl<AuthRepository>()),
    )
    ..registerLazySingleton<LogoutUseCase>(
      () => LogoutUseCase(sl<AuthRepository>()),
    )
    ..registerFactory<AuthBloc>(
      () => AuthBloc(
        checkAuthUseCase: sl<CheckAuthUseCase>(),
        loginUseCase: sl<LoginUseCase>(),
        registerUseCase: sl<RegisterUseCase>(),
        logoutUseCase: sl<LogoutUseCase>(),
      ),
    );
}

void _registerWallet() {
  sl
    ..registerLazySingleton<WalletRemoteDataSource>(
      () => WalletRemoteDataSourceImpl(sl<ApiClient>()),
    )
    ..registerLazySingleton<WalletLocalDataSource>(
      () => WalletLocalDataSourceImpl(sl<SharedPreferences>()),
    )
    ..registerLazySingleton<WalletRepository>(
      () => WalletRepositoryImpl(
        remoteDataSource: sl<WalletRemoteDataSource>(),
        localDataSource: sl<WalletLocalDataSource>(),
      ),
    )
    ..registerLazySingleton<GetBalanceUseCase>(
      () => GetBalanceUseCase(sl<WalletRepository>()),
    )
    ..registerFactory<WalletBloc>(() => WalletBloc(sl<GetBalanceUseCase>()));
}

void _registerTransactions() {
  sl
    ..registerLazySingleton<TransactionRemoteDataSource>(
      () => TransactionRemoteDataSourceImpl(
        sl<ApiClient>(),
        sl<AuthTokenStore>(),
      ),
    )
    ..registerLazySingleton<TransactionRepository>(
      () => TransactionRepositoryImpl(sl<TransactionRemoteDataSource>()),
    )
    ..registerLazySingleton<GetTransactionHistoryUseCase>(
      () => GetTransactionHistoryUseCase(sl<TransactionRepository>()),
    )
    ..registerLazySingleton<SendMoneyUseCase>(
      () => SendMoneyUseCase(sl<TransactionRepository>()),
    )
    ..registerFactory<TransactionBloc>(
      () => TransactionBloc(
        getTransactionHistoryUseCase: sl<GetTransactionHistoryUseCase>(),
        sendMoneyUseCase: sl<SendMoneyUseCase>(),
      ),
    );
}

void _registerNotifications() {
  sl
    ..registerLazySingleton<NotificationRemoteDataSource>(
      () => NotificationRemoteDataSourceImpl(sl<ApiClient>()),
    )
    ..registerLazySingleton<NotificationRepository>(
      () => NotificationRepositoryImpl(sl<NotificationRemoteDataSource>()),
    )
    ..registerLazySingleton<GetNotificationsUseCase>(
      () => GetNotificationsUseCase(sl<NotificationRepository>()),
    )
    ..registerFactory<NotificationCubit>(
      () => NotificationCubit(sl<GetNotificationsUseCase>()),
    );
}
