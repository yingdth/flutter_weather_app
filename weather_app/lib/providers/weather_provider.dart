import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:weather_app/models/weather_model.dart';
import 'package:weather_app/services/weather_service.dart';

class WeatherProvider with ChangeNotifier {
  final WeatherService _weatherService = WeatherService();
  Weather? _weather;
  bool _isLoading = false;
  String _errorMessage = '';

  Weather? get weather => _weather;
  bool get isLoading => _isLoading;
  String get error => _errorMessage;

  Future<void> searchWeather(String cityName) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();
    try {
      _weather = await _weatherService.getWeather(cityName);
    } catch (e) {
      _errorMessage = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> getCurrentLocationWeather() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      // Kiểm tra và xin quyền truy cập vị trí
      final hasPermission = await _handleLocationPermission();
      if (!hasPermission) {
        _errorMessage = 'Quyền truy cập vị trí bị từ chối';
        return;
      }

      final Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );

      _weather = await _weatherService.getWeatherByLocation(
        position.latitude,
        position.longitude,
      );
      _errorMessage = '';
    } catch (e) {
      _errorMessage = e.toString();
      _weather = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

// Phương thức xử lý quyền
  Future<bool> _handleLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _errorMessage = 'Dịch vụ vị trí chưa được bật. Vui lòng bật GPS.';
      return false;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _errorMessage = 'Quyền truy cập vị trí bị từ chối';
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      _errorMessage = 'Quyền truy cập vị trí bị từ chối vĩnh viễn. Vui lòng cấp quyền trong cài đặt.';
      return false;
    }
    return true;
  }


  void clearErrorMessage() {
    _errorMessage = '';
    notifyListeners();
  }
}
