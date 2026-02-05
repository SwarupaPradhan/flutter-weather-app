import 'package:flutter/material.dart';
import 'weather_service.dart';

void main() => runApp(const WeatherApp());

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.lightBlue[50],
      ),
      home: const WeatherPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  final WeatherService _service = WeatherService();
  final TextEditingController _controller = TextEditingController();
  Map<String, dynamic>? weatherData;
  bool isLoading = false;
  String? errorMessage;

  void getWeather() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final data = await _service.fetchWeather(_controller.text.trim());
      setState(() {
        weatherData = data;
      });
    } catch (e) {
      setState(() {
        weatherData = null;
        errorMessage = e.toString().replaceAll("Exception: ", "");
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Widget weatherInfo() {
    if (isLoading) {
      return const CircularProgressIndicator();
    } else if (errorMessage != null) {
      return Text(
        errorMessage!,
        style: const TextStyle(color: Colors.red, fontSize: 16),
      );
    } else if (weatherData != null) {
      final iconCode = weatherData!['weather'][0]['icon'];
      return Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 5,
        margin: const EdgeInsets.symmetric(vertical: 20),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text(
                weatherData!['name'],
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Image.network(
                "http://openweathermap.org/img/wn/$iconCode@2x.png",
                width: 100,
                height: 100,
              ),
              Text(
                "${weatherData!['main']['temp'].toString()} °C",
                style: const TextStyle(fontSize: 28),
              ),
              const SizedBox(height: 10),
              Text(
                weatherData!['weather'][0]['description'],
                style: const TextStyle(fontSize: 20, fontStyle: FontStyle.italic),
              ),
              const SizedBox(height: 10),
              Text(
                "Humidity: ${weatherData!['main']['humidity']}%",
                style: const TextStyle(fontSize: 16),
              ),
              Text(
                "Wind: ${weatherData!['wind']['speed']} m/s",
                style: const TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
      );
    } else {
      return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Weather App")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: "Enter city name",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
              onSubmitted: (_) => getWeather(),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: getWeather,
              icon: const Icon(Icons.cloud),
              label: const Text("Get Weather"),
            ),
            Expanded(
              child: Center(child: weatherInfo()),
            ),
          ],
        ),
      ),
    );
  }
}
