import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class WeatherAlertsPage extends StatefulWidget {
  @override
  _WeatherAlertsPageState createState() => _WeatherAlertsPageState();
}

class _WeatherAlertsPageState extends State<WeatherAlertsPage> {
  List<String> _alerts = [];
  bool _isLoading = true;
  final String _apiKey = 'e636de3cc8d78b3f8e430be8c8f8f262';
  final String _location = 'Tunisia';

  @override
  void initState() {
    super.initState();
    _fetchWeatherAlerts();
  }

  Future<void> _fetchWeatherAlerts() async {
    final url = Uri.parse('https://api.openweathermap.org/data/2.5/alerts?q=$_location&appid=$_apiKey');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        if (jsonData['cod'] == 200) { // Check for successful API response
          final alerts = jsonData['alerts'] as List<dynamic>?;
          setState(() {
            _alerts = alerts?.map((alert) => alert['description'] as String).toList() ?? [];
            _isLoading = false;
          });
        } else {
          setState(() {
            _alerts = ['API Error: ${jsonData['message']}'];
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _alerts = ['Failed to load weather alerts: ${response.statusCode}'];
          _isLoading = false;
        });
      }
    } catch (error) {
      setState(() {
        _alerts = ['Failed to fetch alerts: $error'];
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Weather Alerts'),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _alerts.isEmpty
          ? Center(child: Text('No alerts at the moment.'))
          : ListView.builder(
        itemCount: _alerts.length,
        itemBuilder: (context, index) {
          return Card(
            child: ListTile(
              title: Text('Alert ${index + 1}'),
              subtitle: Text(_alerts[index]),
            ),
          );
        },
      ),
    );
  }
}