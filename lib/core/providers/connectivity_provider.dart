import 'dart:async';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityProvider extends ChangeNotifier {
  bool _isOnline = true;
  Timer? _debounceTimer;
  StreamSubscription? _subscription;
  final _controller = StreamController<bool>.broadcast();

  bool get isOnline => _isOnline;
  Stream<bool> get connectionStream => _controller.stream;

  ConnectivityProvider() {
    _init();
  }

  Future<void> _init() async {
    try {
      // Force online for web demo to avoid confusing "Pending Sync" messages
      // due to browser permission / connectivity API quirks.
      _isOnline = true;
      notifyListeners();

      _subscription = Connectivity().onConnectivityChanged.listen((result) {
        _debounce(() => _updateStatusFromResult(result));
      });
    } catch (e) {
      debugPrint('Connectivity init error: $e');
      _isOnline = true;
      notifyListeners();
    }
  }

  void _updateStatusFromResult(dynamic result) {
    // In this web demo, we will force it to remain online
    // to ensure the user doesn't get stuck in "offline mode".
    if (!_isOnline) {
      _isOnline = true;
      _controller.add(_isOnline);
      notifyListeners();
    }
  }

  void _debounce(VoidCallback action) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(seconds: 2), action);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _subscription?.cancel();
    _controller.close();
    super.dispose();
  }
}
