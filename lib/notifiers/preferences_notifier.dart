import 'package:flutter/material.dart';
import 'package:myledger/models/preferences_model.dart';
import 'package:myledger/services/shared_preferences_service.dart';
import 'package:myledger/utils/result.dart';

class PreferenceNotifier with ChangeNotifier {
  final SharedPreferencesService _preferencesService;
  final Preferences _preferences = Preferences();

  PreferenceNotifier(this._preferencesService);

  bool get isDarkTheme => _preferences.isDarkTheme;
  bool get isUsingLocalContacts => _preferences.isUsingLocalContacts;

  Future<Result<void>> load() async {
    final darkThemeResult = await _preferencesService.getIsDarkTheme();
    switch (darkThemeResult) {
      case Ok<bool>(:final value):
        _preferences.isDarkTheme = value;
        break;
      case Error<bool>(:final error):
        return Result.error(error);
    }

    final localContactsResult = await _preferencesService
        .getIsUsingLocalContacts();
    switch (localContactsResult) {
      case Ok<bool>(:final value):
        _preferences.isUsingLocalContacts = value;
        break;
      case Error<bool>(:final error):
        return Result.error(error);
    }

    notifyListeners();
    return Result.ok(null);
  }

  Future<Result<void>> setDarkTheme(bool newValue) async {
    if (newValue == _preferences.isDarkTheme) return Result.ok(null);

    final result = await _preferencesService.setIsDarkTheme(newValue);
    if (result case Error<void>()) return result;
    _preferences.isDarkTheme = newValue;
    notifyListeners();
    return result;
  }

  Future<Result<void>> setUsingLocalContacts(bool newValue) async {
    if (newValue == _preferences.isUsingLocalContacts) {
      return Result.ok(null);
    }

    final result = await _preferencesService.setIsUsingLocalContacts(newValue);
    if (result case Error<void>()) return result;
    _preferences.isUsingLocalContacts = newValue;
    notifyListeners();
    return result;
  }
}
