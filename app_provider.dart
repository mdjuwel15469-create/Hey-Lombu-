import 'package:flutter/material.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../services/device_service.dart';

class AppProvider extends ChangeNotifier {
  int _currentIndex = 0;
  int _batteryLevel = 0;
  bool _isConnected = true;
  String _currentTime = '';
  String _currentDate = '';

  final DeviceService _deviceService = DeviceService();
  final Battery _battery = Battery();
  final Connectivity _connectivity = Connectivity();

  int get currentIndex => _currentIndex;
  int get batteryLevel => _batteryLevel;
  bool get isConnected => _isConnected;
  String get currentTime => _currentTime;
  String get currentDate => _currentDate;

  AppProvider() {
    _init();
  }

  Future<void> _init() async {
    await _refreshStatus();
    // Update time every minute
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 30));
      _refreshStatus();
      return true;
    });

    // Listen to connectivity
    _connectivity.onConnectivityChanged.listen((results) {
      _isConnected = !results.contains(ConnectivityResult.none);
      notifyListeners();
    });
  }

  Future<void> _refreshStatus() async {
    try {
      _batteryLevel = await _battery.batteryLevel;
    } catch (_) {}
    _currentTime = _deviceService.getCurrentTime();
    _currentDate = _deviceService.getCurrentDate();
    notifyListeners();
  }

  void setIndex(int index) {
    _currentIndex = index;
    notifyListeners();
  }
}
