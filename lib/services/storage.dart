import 'package:hive/hive.dart';

class Storage {
  static final Box _systemBox = Hive.box('system');

  static int get xp => _systemBox.get('xp', defaultValue: 0);
  static int get failures => _systemBox.get('failures', defaultValue: 0);
  static String get lastDate => _systemBox.get('lastDate', defaultValue: '');
  static bool get hardMode => _systemBox.get('hardMode', defaultValue: true);
  static String? get xpFreezeUntil => _systemBox.get('xpFreezeUntil');

  static void saveSystem({
    required int xp,
    required int failures,
    required DateTime lastDate,
    required bool hardMode,
    DateTime? xpFreezeUntil,
  }) {
    _systemBox.put('xp', xp);
    _systemBox.put('failures', failures);
    _systemBox.put('lastDate', lastDate.toIso8601String());
    _systemBox.put('hardMode', hardMode);
    
    if (xpFreezeUntil != null) {
      _systemBox.put('xpFreezeUntil', xpFreezeUntil.toIso8601String());
    } else {
      _systemBox.delete('xpFreezeUntil');
    }
  }

  static Future<void> clearSystem() async {
    await _systemBox.clear();
    await Hive.box('system_logs').clear();
  }
}
