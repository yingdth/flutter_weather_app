import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/weather_model.dart';
import '../providers/weather_provider.dart';

class WeatherPage extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _WeatherPageState();
  }
}

class _WeatherPageState extends State<WeatherPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Weather App'),
        backgroundColor: Colors.blue,
        elevation: 0,
      ),
      body: Consumer<WeatherProvider>(
        builder: (context, weatherProvider, child) {
          return Padding(
            padding: EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Ô tìm kiếm
                _buildSearchBox(weatherProvider),
                SizedBox(height: 20),

                // Hiển thị trạng thái loading/error/weather
                if (weatherProvider.isLoading)
                  _buildLoading()
                else if (weatherProvider.error.isNotEmpty)
                  _buildError(weatherProvider.error, weatherProvider)
                else if (weatherProvider.weather != null)
                  _buildWeatherInfo(weatherProvider.weather!)
                else
                  _buildEmptyState(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSearchBox(WeatherProvider weatherProvider) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Nhập tên thành phố...',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 16),
            ),
            onSubmitted: (value) => _searchWeather(weatherProvider),
          ),
        ),
        SizedBox(width: 10),
        IconButton(
          icon: Icon(Icons.search, color: Colors.blue),
          onPressed: () => _searchWeather(weatherProvider),
          style: IconButton.styleFrom(
            backgroundColor: Colors.blue.shade50,
            padding: EdgeInsets.all(16),
          ),
        ),
        IconButton(
          icon: Icon(Icons.my_location, color: Colors.green),
          onPressed: () => _getCurrentLocationWeather(weatherProvider),
          style: IconButton.styleFrom(
            backgroundColor: Colors.green.shade50,
            padding: EdgeInsets.all(16),
          ),
        ),
      ],
    );
  }

  void _getCurrentLocationWeather(WeatherProvider weatherProvider) {
    weatherProvider.getCurrentLocationWeather();
  }

  Widget _buildLoading() {
    return Expanded(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Đang tải dữ liệu thời tiết...'),
          ],
        ),
      ),
    );
  }

  Widget _buildError(String error, WeatherProvider weatherProvider) {
    return Expanded(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, color: Colors.red, size: 64),
            SizedBox(height: 16),
            Text(
              error,
              style: TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => weatherProvider.clearErrorMessage(),
              child: Text('Thử lại'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherInfo(Weather weather) {
    return Expanded(
      child: SingleChildScrollView(
        child: Column(
          children: [
            // Thông tin chính
            Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      weather.cityName,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      '${weather.temperature.round()}°C',
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      _capitalizeFirstLetter(weather.description),
                      style: TextStyle(fontSize: 18),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20),

            // Thông tin chi tiết
            Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildDetailItem(
                      'Độ ẩm',
                      '${weather.humidity.round()}%',
                      Icons.water_drop,
                    ),
                    _buildDetailItem(
                      'Gió',
                      '${weather.windSpeed} m/s',
                      Icons.air,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(String title, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.blue),
        SizedBox(height: 8),
        Text(title, style: TextStyle(fontSize: 12)),
        Text(
          value,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Expanded(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, size: 64, color: Colors.grey.shade400),
            SizedBox(height: 16),
            Text(
              'Nhập tên thành phố để xem thời tiết',
              style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  void _searchWeather(WeatherProvider weatherProvider) {
    if (_searchController.text.trim().isNotEmpty) {
      weatherProvider.searchWeather(_searchController.text.trim());
    }
  }

  String _capitalizeFirstLetter(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
}
