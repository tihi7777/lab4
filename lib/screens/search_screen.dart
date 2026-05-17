import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:weather_app/providers/weather_provider.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Tìm kiếm thành phố',
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Ô nhập liệu tìm kiếm
            TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white),
              autofocus: true, // Tự động mở bàn phím khi vào màn hình
              decoration: InputDecoration(
                hintText: 'Nhập tên thành phố (vd: Hanoi, Tokyo...)',
                hintStyle: const TextStyle(color: Colors.white54),
                prefixIcon: const Icon(Icons.search, color: Colors.white70),
                filled: true,
                fillColor: Colors.white.withOpacity(0.1),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
              // Khi người dùng bấm Enter/Search trên bàn phím
              onSubmitted: (value) async {
                if (value.trim().isNotEmpty) {
                  // Đóng bàn phím
                  FocusScope.of(context).unfocus();

                  // Gọi Provider tải dữ liệu thành phố mới
                  await context.read<WeatherProvider>().fetchWeatherByCity(
                    value.trim(),
                  );

                  // Tải xong thì quay trở lại màn hình chính
                  if (context.mounted) {
                    Navigator.pop(context);
                  }
                }
              },
            ),

            const SizedBox(height: 30),

            // Nút bấm nhanh để lấy lại vị trí hiện tại
            ListTile(
              leading: const Icon(
                Icons.my_location,
                color: Colors.blueAccent,
                size: 30,
              ),
              title: const Text(
                'Sử dụng vị trí hiện tại',
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              tileColor: Colors.white.withOpacity(0.05),
              onTap: () async {
                await context.read<WeatherProvider>().fetchWeatherByLocation();
                if (context.mounted) {
                  Navigator.pop(context);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
