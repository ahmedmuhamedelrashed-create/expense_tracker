import 'package:hive_ce/hive.dart';

class SettingsLocalDataSource {
  SettingsLocalDataSource(this._box);

  static const boxName = 'settings';

  final Box<String> _box;

  String? get languageCode => _box.get('language');
  String? get themeMode => _box.get('theme');

  Future<void> setLanguageCode(String code) => _box.put('language', code);
  Future<void> setThemeMode(String name) => _box.put('theme', name);
}
