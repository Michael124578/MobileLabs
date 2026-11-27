import 'package:shared_preferences/shared_preferences.dart';

class CalibrationStore {
  static final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  static const String _keyX = 'offset_x';
  static const String _keyY = 'offset_y';
  static const String _keyZ = 'offset_z';

  static Future<void> save(List<double> offsets) async {
    await _prefs.setDouble(_keyX, offsets[0]);
    await _prefs.setDouble(_keyY, offsets[1]);
    await _prefs.setDouble(_keyZ, offsets[2]);
  }

  static Future<List<double>> load() async {
    final x = await _prefs.getDouble(_keyX) ?? 0.0;
    final y = await _prefs.getDouble(_keyY) ?? 0.0;
    final z = await _prefs.getDouble(_keyZ) ?? 0.0;
    return [x, y, z];
  }
}