import 'dart:async';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityViewModel extends ChangeNotifier {
  bool _isOffline = false;
  bool get isOffline => _isOffline;

  late StreamSubscription<List<ConnectivityResult>> _subscription;

  ConnectivityViewModel() {
    _checkInitialStatus();
    _subscription = Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> results) {
      final bool offline = results.contains(ConnectivityResult.none);
      if (_isOffline != offline) {
        _isOffline = offline;
        notifyListeners();
      }
    });
  }

  Future<void> _checkInitialStatus() async {
    final results = await Connectivity().checkConnectivity();
    _isOffline = results.contains(ConnectivityResult.none);
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
