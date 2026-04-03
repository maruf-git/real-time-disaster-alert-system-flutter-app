class AppWeather {
  final double temperature;
  final double humidity;
  final double rain;
  final double windSpeed;
  final double? aqi;
  final DateTime time;

  AppWeather({
    required this.temperature,
    required this.humidity,
    required this.rain,
    required this.windSpeed,
    this.aqi,
    required this.time,
  });

  factory AppWeather.fromJson(Map<String, dynamic> json) {
    return AppWeather(
      temperature: (json['temperature'] ?? 0).toDouble(),
      humidity: (json['humidity'] ?? 0).toDouble(),
      rain: (json['rain'] ?? 0).toDouble(),
      windSpeed: (json['wind_speed'] ?? 0).toDouble(),
      aqi: json['aqi'] != null ? (json['aqi']).toDouble() : null,
      time: json['time'] != null
          ? DateTime.parse(json['time'])
          : DateTime.now(),
    );
  }
}

class AppEarthquake {
  final double magnitude;
  final String place;
  final double? distance;
  final DateTime time;

  AppEarthquake({
    required this.magnitude,
    required this.place,
    this.distance,
    required this.time,
  });

  factory AppEarthquake.fromJson(Map<String, dynamic> json) {
    return AppEarthquake(
      magnitude: (json['magnitude'] ?? 0).toDouble(),
      place: json['place'] ?? 'Unknown location',
      distance: json['distance'] != null ? (json['distance']).toDouble() : null,
      time: json['time'] != null
          ? DateTime.parse(json['time'])
          : DateTime.now(),
    );
  }
}
