import 'package:weather_app/models/weather_model.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService{
  static const _apiKey = "f8781fb56119bbae0c8f069003caf046";
  static const _baseUrl = "https://api.openweathermap.org/data/2.5";

  Future<Weather> getWeather(String cityName) async{
    try{
      final response = await http.get(Uri.parse("$_baseUrl/weather?q=$cityName&appid=$_apiKey&units=metric&lang=vi"));

      if(response.statusCode == 200){
        final Map<String, dynamic> data = jsonDecode(response.body);
        return Weather.fromJson(data);
      }else{
        throw Exception("Lỗi khi lấy thông tin thời tiết");
      }
    }catch(e){
      throw Exception("Lỗi kết nối đến API: $e");
    }
  }

  Future<Weather> getWeatherByLocation(double latitude, double longitude) async {
    try{
      final response = await http.get(Uri.parse("$_baseUrl/weather?lat=$latitude&lon=$longitude&appid=$_apiKey&units=metric&lang=vi"));
      if(response.statusCode == 200){
        final Map<String, dynamic> data = jsonDecode(response.body);
        return Weather.fromJson(data);
      }else{
        throw Exception("Lỗi khi lấy thông tin thời tiết");
      }
    }catch(e){
      throw Exception("Lỗi kết nối đến API: $e");
    }
  }
}