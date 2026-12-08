library shared_preferences;

import 'dart:async';

class SharedPreferences {
  static Map<String, Object> _mockValues = {};

  static void setMockInitialValues(Map<String, Object> values) {
    _mockValues = Map<String, Object>.from(values);
  }

  static Future<SharedPreferences> getInstance() async {
    return SharedPreferences._();
  }

  SharedPreferences._();

  List<String>? getStringList(String key) {
    final val = _mockValues[key];
    if (val is List<String>) return List<String>.from(val);
    if (val is List) return val.map((e) => e.toString()).toList();
    return null;
  }

  Future<bool> setStringList(String key, List<String> value) async {
    _mockValues[key] = List<String>.from(value);
    return true;
  }

  String? getString(String key) {
    return _mockValues[key] as String?;
  }

  Future<bool> setString(String key, String value) async {
    _mockValues[key] = value;
    return true;
  }

  Future<bool> remove(String key) async {
    _mockValues.remove(key);
    return true;
  }

  Future<bool> clear() async {
    _mockValues.clear();
    return true;
  }
}
