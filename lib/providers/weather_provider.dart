import 'package:flutter/material.dart';
import 'package:weather_app/models/weather_model.dart';
import 'package:weather_app/models/forecast_model.dart';
import 'package:weather_app/services/weather_service.dart';
import 'package:weather_app/services/location_service.dart';
import 'package:weather_app/services/storage_service.dart';

// Các trạng thái của ứng dụng
enum WeatherState { initial, loading, loaded, error }

class WeatherProvider extends ChangeNotifier {
  final WeatherService _weatherService;
  final LocationService _locationService;
  final StorageService _storageService;

  WeatherModel? _currentWeather;
  List<ForecastModel> _forecast = [];
  WeatherState _state = WeatherState.initial;
  String _errorMessage = '';

  WeatherProvider(
    this._weatherService,
    this._locationService,
    this._storageService,
  );

  // Getters để giao diện (UI) có thể đọc dữ liệu
  WeatherModel? get currentWeather => _currentWeather;
  List<ForecastModel> get forecast => _forecast;
  WeatherState get state => _state;
  String get errorMessage => _errorMessage;

  // 1. Lấy thời tiết theo tên thành phố (Dùng cho ô tìm kiếm)
  Future<void> fetchWeatherByCity(String cityName) async {
    _state = WeatherState.loading;
    notifyListeners(); // Báo cho UI hiển thị vòng loading

    try {
      _currentWeather = await _weatherService.getCurrentWeatherByCity(cityName);
      _forecast = await _weatherService.getForecast(cityName);

      // Lưu lại cache để dùng lúc mất mạng
      await _storageService.saveWeatherData(_currentWeather!);

      _state = WeatherState.loaded;
      _errorMessage = '';
    } catch (e) {
      _state = WeatherState.error;
      _errorMessage = 'Không tìm thấy thành phố này hoặc lỗi mạng.';
    }

    notifyListeners(); // Báo cho UI cập nhật lại màn hình
  }

  // 2. Lấy thời tiết theo vị trí GPS hiện tại
  Future<void> fetchWeatherByLocation() async {
    _state = WeatherState.loading;
    notifyListeners();

    try {
      final position = await _locationService.getCurrentLocation();
      _currentWeather = await _weatherService.getCurrentWeatherByCoordinates(
        position.latitude,
        position.longitude,
      );

      // Lấy thêm tên thành phố từ tọa độ để gọi dự báo 5 ngày
      final cityName = await _locationService.getCityName(
        position.latitude,
        position.longitude,
      );

      _forecast = await _weatherService.getForecast(cityName);
      await _storageService.saveWeatherData(_currentWeather!);

      _state = WeatherState.loaded;
      _errorMessage = '';
    } catch (e) {
      _state = WeatherState.error;
      _errorMessage = e.toString();

      // Nếu lỗi (ví dụ: mất mạng), thử load dữ liệu cũ từ cache lên
      await loadCachedWeather();
    }

    notifyListeners();
  }

  // 3. Load dữ liệu từ Cache (Offline Support)
  Future<void> loadCachedWeather() async {
    final cachedWeather = await _storageService.getCachedWeather();
    if (cachedWeather != null) {
      _currentWeather = cachedWeather;
      _state = WeatherState.loaded;
      _errorMessage = 'Mất mạng. Đang hiển thị dữ liệu cũ (Offline)';
      notifyListeners();
    }
  }

  // 4. Kéo xuống để làm mới (Pull to refresh)
  Future<void> refreshWeather() async {
    if (_currentWeather != null) {
      await fetchWeatherByCity(_currentWeather!.cityName);
    } else {
      await fetchWeatherByLocation();
    }
  }
}
