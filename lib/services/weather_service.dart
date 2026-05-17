import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:weather_app/config/api_config.dart';
import 'package:weather_app/models/weather_model.dart';
import 'package:weather_app/models/forecast_model.dart';

class WeatherService {
  // Lấy thời tiết hiện tại theo tên thành phố
  Future<WeatherModel> getCurrentWeatherByCity(String cityName) async {
    try {
      final url = ApiConfig.buildUrl(ApiConfig.currentWeather, {'q': cityName});

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        return WeatherModel.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        throw Exception('Không tìm thấy thành phố này');
      } else {
        throw Exception('Lỗi khi tải dữ liệu thời tiết');
      }
    } catch (e) {
      throw Exception('Lỗi: $e');
    }
  }

  // Lấy thời tiết hiện tại theo tọa độ GPS (Kinh độ, vĩ độ)
  Future<WeatherModel> getCurrentWeatherByCoordinates(
    double lat,
    double lon,
  ) async {
    try {
      final url = ApiConfig.buildUrl(ApiConfig.currentWeather, {
        'lat': lat.toString(),
        'lon': lon.toString(),
      });

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        return WeatherModel.fromJson(json.decode(response.body));
      } else {
        throw Exception('Lỗi khi tải dữ liệu thời tiết');
      }
    } catch (e) {
      throw Exception('Lỗi: $e');
    }
  }

  // Lấy dự báo thời tiết 5 ngày (mỗi 3 giờ)
  Future<List<ForecastModel>> getForecast(String cityName) async {
    try {
      final url = ApiConfig.buildUrl(ApiConfig.forecast, {'q': cityName});

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> forecastList = data['list'];

        return forecastList
            .map((item) => ForecastModel.fromJson(item))
            .toList();
      } else {
        throw Exception('Lỗi khi tải dữ liệu dự báo');
      }
    } catch (e) {
      throw Exception('Lỗi: $e');
    }
  }
}
