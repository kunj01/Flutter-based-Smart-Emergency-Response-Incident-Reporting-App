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
      final result = await Connectivity().checkConnectivity();
      _updateStatusFromResult(result);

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
    final wasOnline = _isOnline;
    // Support both old single ConnectivityResult and new List<ConnectivityResult>
    if (result is List) {
      _isOnline = result.any((r) => r != ConnectivityResult.none);
    } else {
      _isOnline = result != ConnectivityResult.none;
    }
    if (_isOnline != wasOnline) {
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
