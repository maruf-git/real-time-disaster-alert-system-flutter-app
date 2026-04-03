import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/location.dart';
import '../models/alert.dart';
import '../models/disaster.dart';
import '../models/weather.dart';

class ApiService {
  // For physical Android devices on WiFi, use the PC's local IP address
  static final String baseUrl = 'http://10.37.21.10:5000/api';

  Future<List<AppLocation>> fetchActiveLocations() async {
    final response = await http.get(
      Uri.parse('$baseUrl/admin/locations?limit=all&activeOnly=true'),
    );
    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      final List data = jsonResponse['data'] ?? [];
      return data.map((json) => AppLocation.fromJson(json)).toList();
    }
    throw Exception('Failed to load locations');
  }

  Future<List<AppDisaster>> fetchActiveDisasters() async {
    final response = await http.get(
      Uri.parse('$baseUrl/admin/disasters?limit=all&activeOnly=true'),
    );
    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      final List data = jsonResponse['data'] ?? [];
      return data.map((json) => AppDisaster.fromJson(json)).toList();
    }
    throw Exception('Failed to load disasters');
  }

  Future<List<AppAlert>> fetchActiveAlerts({int? locationId}) async {
    String url = '$baseUrl/alerts';
    if (locationId != null) {
      url += '?location_id=$locationId';
    }

    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((json) => AppAlert.fromJson(json)).toList();
    }
    throw Exception('Failed to load alerts');
  }

  Future<List<Map<String, dynamic>>> fetchAlertStats() async {
    final response = await http.get(Uri.parse('$baseUrl/alerts/stats'));
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((item) => item as Map<String, dynamic>).toList();
    }
    throw Exception('Failed to load alert stats');
  }

  Future<Map<String, dynamic>> fetchCurrentWeather(int locationId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/weather/current?location_id=$locationId'),
    );
    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      return {
        'weather': jsonResponse['weather'] != null
            ? AppWeather.fromJson(jsonResponse['weather'])
            : null,
        'earthquake': jsonResponse['earthquake'] != null
            ? AppEarthquake.fromJson(jsonResponse['earthquake'])
            : null,
      };
    }
    throw Exception('Failed to load weather data');
  }
}
