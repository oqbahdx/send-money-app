import 'dart:async';
import 'dart:io';
import 'package:signalr_netcore/signalr_client.dart';

import '../../core/utils/auth_token_store.dart';

typedef TransactionCallback = void Function(TransactionNotification notification);

class TransactionNotification {
  final String transactionId;
  final String senderPhoneNumber;
  final String receiverPhoneNumber;
  final double amount;
  final String referenceNumber;
  final DateTime createdAt;

  TransactionNotification({
    required this.transactionId,
    required this.senderPhoneNumber,
    required this.receiverPhoneNumber,
    required this.amount,
    required this.referenceNumber,
    required this.createdAt,
  });

  factory TransactionNotification.fromJson(Map<String, dynamic> json) {
    return TransactionNotification(
      transactionId: json['transactionId'] as String? ?? '',
      senderPhoneNumber: json['senderPhoneNumber'] as String? ?? '',
      receiverPhoneNumber: json['receiverPhoneNumber'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      referenceNumber: json['referenceNumber'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}

class SignalRService {
  SignalRService(this._tokenStore);
  final AuthTokenStore _tokenStore;
  HubConnection? _hubConnection;
  TransactionCallback? _onNewTransaction;
  bool _isConnected = false;
  Timer? _reconnectTimer;

  bool get isConnected => _isConnected;

  void onNewTransaction(TransactionCallback callback) {
    _onNewTransaction = callback;
  }

  String _getHubUrl(String token) {
    final baseUrl = Platform.isAndroid
        ? 'http://10.0.2.2:5191/hubs/notifications'
        : 'http://localhost:5191/hubs/notifications';
    final encodedToken = Uri.encodeComponent(token);
    return '$baseUrl?access_token=$encodedToken';
  }

  Future<void> connect() async {
    if (_hubConnection != null && _isConnected) return;

    final token = await _tokenStore.getAccessToken();
    if (token == null || token.isEmpty) return;

    final hubUrl = _getHubUrl(token);
    _hubConnection = HubConnectionBuilder()
        .withUrl(hubUrl)
        .withAutomaticReconnect(retryDelays: [0, 2, 5, 10, 30])
        .build();

    _hubConnection!.on('NewTransaction', _handleNewTransaction);

    _hubConnection!.onclose(({error}) {
      _isConnected = false;
      _scheduleReconnect();
    });

    try {
      await _hubConnection!.start();
      _isConnected = true;
    } catch (e) {
      _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 5), () {
      if (!_isConnected) {
        connect();
      }
    });
  }

  void _handleNewTransaction(List<dynamic>? arguments) {
    if (arguments == null || arguments.isEmpty) return;

    final data = arguments.first as Map<String, dynamic>?;
    if (data == null) return;

    final notification = TransactionNotification.fromJson(data);
    _onNewTransaction?.call(notification);
  }

  Future<void> disconnect() async {
    _reconnectTimer?.cancel();
    await _hubConnection?.stop();
    _hubConnection = null;
    _isConnected = false;
  }

  Future<void> reconnect() async {
    await disconnect();
    await connect();
  }
}