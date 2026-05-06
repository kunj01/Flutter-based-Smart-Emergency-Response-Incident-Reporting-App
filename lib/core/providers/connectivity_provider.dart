import 'dart:async';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityProvider extends ChangeNotifier {
  bool _isOnline = true;
  Timer? _debounceTimer;
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  final _controller = StreamController<bool>.broadcast();

  bool get isOnline => _isOnline;
  Stream<bool> get connectionStream => _controller.stream;

  ConnectivityProvider() {
    _init();
  }

  Future<void> _init() async {
    try {
      final results = await Connectivity().checkConnectivity();
      _updateStatus(results);

      _subscription = Connectivity()
          .onConnectivityChanged
          .listen((List<ConnectivityResult> results) {
        _debounce(() => _updateStatus(results));
      });
    } catch (e) {
      debugPrint('Connectivity init error: $e');
      _isOnline = true; // Assume online on web if error
      notifyListeners();
    }
  }

  void _updateStatus(List<ConnectivityResult> results) {
    final wasOnline = _isOnline;
    _isOnline = results.any(
      (r) => r != ConnectivityResult.none,
    );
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
