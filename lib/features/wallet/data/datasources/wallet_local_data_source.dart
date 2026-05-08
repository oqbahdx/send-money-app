import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/storage_keys.dart';
import '../models/wallet_balance_model.dart';

abstract class WalletLocalDataSource {
  Future<void> cacheBalance(WalletBalanceModel balance);

  Future<WalletBalanceModel?> getCachedBalance();
}

class WalletLocalDataSourceImpl implements WalletLocalDataSource {
  WalletLocalDataSourceImpl(this._prefs);

  final SharedPreferences _prefs;

  @override
  Future<void> cacheBalance(WalletBalanceModel balance) async {
    await _prefs.setString(
      StorageKeys.cachedBalance,
      jsonEncode(balance.toJson()),
    );
  }

  @override
  Future<WalletBalanceModel?> getCachedBalance() async {
    final raw = _prefs.getString(StorageKeys.cachedBalance);
    if (raw == null || raw.isEmpty) {
      return null;
    }

    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      return null;
    }

    return WalletBalanceModel.fromJson(decoded);
  }
}
