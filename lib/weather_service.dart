import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  final String apiKey = "abd2c4b12a1a90d29996d4466a29427e"; // Your API key
  final String baseUrl = "https://api.openweathermap.org/data/2.5/weather";

  Future<Map<String, dynamic>> fetchWeather(String city) async {
    final url = Uri.parse("$baseUrl?q=$city&appid=$apiKey&units=metric");

    try {
      final response = await http.get(url);

      print("URL: $url");
      print("Status: ${response.statusCode}");
      print("Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else if (response.statusCode == 404) {
        throw Exception("City not found");
      } else if (response.statusCode == 401) {
        throw Exception("Invalid API key");
      } else {
        throw Exception("Failed to fetch weather");
      }
    } catch (e) {
      print("Error: $e");
      throw Exception("Failed to fetch weather: $e");
    }
  }
}
