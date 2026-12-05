import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/settings_local_data_source.dart';

class SettingsState extends Equatable {
  const SettingsState({required this.locale, required this.themeMode});

  final Locale locale;
  final ThemeMode themeMode;

  @override
  List<Object?> get props => [locale, themeMode];
}

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._source)
    : super(
        SettingsState(
          locale: Locale(_source.languageCode ?? 'en'),
          themeMode: ThemeMode.values.firstWhere(
            (m) => m.name == _source.themeMode,
            orElse: () => ThemeMode.system,
          ),
        ),
      );

  final SettingsLocalDataSource _source;

  static const supportedLanguageCodes = ['en', 'ar'];

  Future<void> setLanguage(String code) async {
    await _source.setLanguageCode(code);
    emit(SettingsState(locale: Locale(code), themeMode: state.themeMode));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _source.setThemeMode(mode.name);
    emit(SettingsState(locale: state.locale, themeMode: mode));
  }
}
