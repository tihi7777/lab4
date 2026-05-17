import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:weather_app/providers/weather_provider.dart';
import 'package:weather_app/widgets/current_weather_card.dart';
import 'package:weather_app/widgets/weather_detail_item.dart';
import 'package:weather_app/widgets/forecast_list.dart';
import 'package:weather_app/screens/search_screen.dart';
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Vừa mở app lên là tự động lấy vị trí và gọi thời tiết luôn
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WeatherProvider>().fetchWeatherByLocation();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(
        0xFF121212,
      ), // Nền tối hiện đại cho app thời tiết
      appBar: AppBar(
        title: const Text(
          'Thời Tiết',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () {
             IconButton(
         icon: const Icon(Icons.search, color: Colors.white),
         onPressed: () {
           // Mở màn hình tìm kiếm
           Navigator.push(
             context,
             MaterialPageRoute(builder: (context) => const SearchScreen()),
           );
         },
       ),
            },
          ),
        ],
      ),
      // Bọc RefreshIndicator để kéo màn hình xuống tải lại dữ liệu
      body: RefreshIndicator(
        onRefresh: () => context.read<WeatherProvider>().refreshWeather(),
        child: Consumer<WeatherProvider>(
          builder: (context, provider, child) {
            // 1. Trạng thái đang tải dữ liệu
            if (provider.state == WeatherState.loading) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.white),
              );
            }

            // 2. Trạng thái bị lỗi
            if (provider.state == WeatherState.error) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 60,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      provider.errorMessage,
                      style: const TextStyle(color: Colors.white),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => provider.fetchWeatherByLocation(),
                      child: const Text('Thử lại'),
                    ),
                  ],
                ),
              );
            }

            // 3. Không có dữ liệu
            if (provider.currentWeather == null) {
              return const Center(
                child: Text(
                  'Chưa có dữ liệu',
                  style: TextStyle(color: Colors.white),
                ),
              );
            }

            // 4. Đã có dữ liệu -> Vẽ giao diện hiển thị
            final weather = provider.currentWeather!;

            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // --- Thẻ thời tiết chính ---
                  CurrentWeatherCard(weather: weather),

                  const SizedBox(height: 30),

                  // --- Khu vực hiển thị chi tiết ---
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(
                        0.05,
                      ), // Nền xám trong suốt
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        WeatherDetailItem(
                          icon: Icons.water_drop_outlined,
                          title: 'Độ ẩm',
                          value: '${weather.humidity}%',
                        ),
                        WeatherDetailItem(
                          icon: Icons.air,
                          title: 'Sức gió',
                          value: '${weather.windSpeed} m/s',
                        ),
                        WeatherDetailItem(
                          icon: Icons.speed,
                          title: 'Áp suất',
                          value: '${weather.pressure} hPa',
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                ForecastList(forecasts: provider.forecast),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
