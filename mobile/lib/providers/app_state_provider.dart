
import 'package:first_flutter_project/services/local_storage_service.dart';
import 'package:flutter/material.dart';

class AppStateProvider extends ChangeNotifier {

  final LocalStorageService _localStorageService = LocalStorageService();

  bool _isFirstTime = true;
  bool _isDarkMode = false;

  bool get isFirstTime => _isFirstTime;
  bool get isDarkMode => _isDarkMode;

  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  Future<void> init() async {
    _isFirstTime = await _localStorageService.getIsFirstTime();
    _isDarkMode = await _localStorageService.getIsDarkMode();
    notifyListeners();
  }

  Future<void> setFirstTime() async {
    await _localStorageService.setIsFirstTime();
    _isFirstTime = false;
    notifyListeners();
  }

  Future<void> setDarkMode() async {
    await _localStorageService.setIsDarkMode(!_isDarkMode);
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }
}