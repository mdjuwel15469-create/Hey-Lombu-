import 'package:battery_plus/battery_plus.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:intl/intl.dart';

class DeviceService {
  final Battery _battery = Battery();
  final Connectivity _connectivity = Connectivity();
  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();

  Future<String> getBatteryInfo() async {
    try {
      final level = await _battery.batteryLevel;
      final state = await _battery.batteryState;
      String stateStr = state == BatteryState.charging
          ? 'charging'
          : state == BatteryState.full
              ? 'fully charged'
              : 'discharging';
      return "Battery is at $level%, currently $stateStr.";
    } catch (_) {
      return "Unable to get battery information.";
    }
  }

  Future<String> getConnectivityInfo() async {
    try {
      final results = await _connectivity.checkConnectivity();
      if (results.contains(ConnectivityResult.wifi)) {
        return "Connected to WiFi.";
      } else if (results.contains(ConnectivityResult.mobile)) {
        return "Connected via mobile data.";
      } else if (results.contains(ConnectivityResult.none)) {
        return "No internet connection detected.";
      }
      return "Connection status unknown.";
    } catch (_) {
      return "Unable to check connectivity.";
    }
  }

  String getCurrentTime() {
    final now = DateTime.now();
    return DateFormat('hh:mm a').format(now);
  }

  String getCurrentDate() {
    final now = DateTime.now();
    return DateFormat('EEEE, MMMM d, yyyy').format(now);
  }

  String getDateTime() {
    final now = DateTime.now();
    return "${DateFormat('hh:mm a').format(now)} — ${DateFormat('EEE, MMM d').format(now)}";
  }

  Future<Map<String, String>> getDeviceInfo() async {
    try {
      final info = await _deviceInfo.androidInfo;
      return {
        'brand': info.brand,
        'model': info.model,
        'android': info.version.release,
        'sdk': info.version.sdkInt.toString(),
      };
    } catch (_) {
      return {'brand': 'Unknown', 'model': 'Android Device'};
    }
  }

  Future<String> getFullStatus() async {
    final battery = await getBatteryInfo();
    final connection = await getConnectivityInfo();
    final time = getCurrentTime();
    final date = getCurrentDate();
    return "Time: $time\nDate: $date\n$battery\n$connection";
  }
}
