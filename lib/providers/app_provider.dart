import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/location.dart';
import '../models/alert.dart';
import '../models/weather.dart';
import '../models/disaster.dart';
import '../services/api_service.dart';
import 'package:audioplayers/audioplayers.dart';

class AppProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<AppLocation> locations = [];
  AppLocation? selectedLocation;

  AppWeather? currentWeather;
  AppEarthquake? currentEarthquake;
  List<AppAlert> allAlerts = [];
  List<AppAlert> activeAlertsForLocation = [];
  Map<String, int> alertStats = {};

  List<AppDisaster> allDisasters = [];

  bool isLoading = true;
  String? error;
  Timer? _pollingTimer;

  bool sirenEnabled = true;
  bool sirenMuted = false;
  bool emergencyDismissed = false;
  bool audioPlaying = false;
  bool isDarkMode = true;
  final AudioPlayer _audioPlayer = AudioPlayer();
  final Set<int> _processedAlertIds = {};

  AppProvider() {
    init();
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  Future<void> init() async {
    try {
      isLoading = true;
      notifyListeners();

      locations = await _apiService.fetchActiveLocations();
      try {
        allDisasters = await _apiService.fetchActiveDisasters();
      } catch (e) {
        // Fallback or ignore if fails
        print('Could not load disasters: $e');
      }

      final prefs = await SharedPreferences.getInstance();
      final savedIdStr = prefs.getString('alert_location_id');
      final sirenPref = prefs.getBool('alert_siren_enabled');
      final darkPref = prefs.getBool('app_dark_mode');

      if (sirenPref != null) sirenEnabled = sirenPref;
      if (darkPref != null) isDarkMode = darkPref;

      if (locations.isNotEmpty) {
        if (savedIdStr != null) {
          final savedId = int.tryParse(savedIdStr);
          selectedLocation = locations.firstWhere(
            (l) => l.id == savedId,
            orElse: () => locations.first,
          );
        } else {
          selectedLocation = locations.first;
        }
      }

      await fetchDashboardData();

      // Poll every 30 seconds
      _pollingTimer = Timer.periodic(const Duration(seconds: 30), (_) {
        fetchDashboardData();
      });
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> selectLocation(AppLocation location) async {
    selectedLocation = location;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('alert_location_id', location.id.toString());

    _processedAlertIds.clear();
    sirenMuted = false;
    emergencyDismissed = false;

    isLoading = true;
    notifyListeners();

    await fetchDashboardData();

    isLoading = false;
    notifyListeners();
  }

  Future<void> fetchDashboardData() async {
    try {
      if (selectedLocation != null) {
        final weatherData = await _apiService.fetchCurrentWeather(
          selectedLocation!.id,
        );
        currentWeather = weatherData['weather'];
        currentEarthquake = weatherData['earthquake'];
      }

      allAlerts = await _apiService.fetchActiveAlerts(locationId: selectedLocation?.id);

      try {
        final rawStats = await _apiService.fetchAlertStats();
        alertStats.clear();
        for (var st in rawStats) {
          final count = (st['total'] as num).toInt();
          final dId = (st['disaster_id'] as num).toInt();
          // Find disaster name
          final disasterName = allDisasters.firstWhere(
            (d) => d.id == dId, 
            orElse: () => AppDisaster(id: dId, name: 'Other'),
          ).name;
          alertStats[disasterName] = (alertStats[disasterName] ?? 0) + count;
        }
      } catch (e) {
        print('Could not load alert stats: $e');
      }

      if (selectedLocation != null) {
        activeAlertsForLocation = allAlerts
            .where((a) => a.locationId == selectedLocation!.id && a.isActive)
            .toList();

        if (activeAlertsForLocation.isNotEmpty) {
          final newestId = activeAlertsForLocation.first.id;
          if (!_processedAlertIds.contains(newestId)) {
            _processedAlertIds.add(newestId);
            emergencyDismissed = false;
            sirenMuted = false;
          }
        }
      } else {
        activeAlertsForLocation = [];
      }

      _evaluateAudio();
      error = null;
    } catch (e) {
      error = e.toString();
    }
    notifyListeners();
  }

  void _evaluateAudio() async {
    if (activeAlertsForLocation.isNotEmpty &&
        !emergencyDismissed &&
        !sirenMuted &&
        sirenEnabled) {
      if (!audioPlaying) {
        audioPlaying = true;
        notifyListeners();
        await _audioPlayer.setReleaseMode(ReleaseMode.loop);
        await _audioPlayer.play(
          UrlSource(
            'https://assets.mixkit.co/active_storage/sfx/2869/2869-preview.mp3',
          ),
        );
      }
    } else {
      if (audioPlaying) {
        audioPlaying = false;
        notifyListeners();
        await _audioPlayer.stop();
      }
    }
  }

  void toggleSiren() async {
    sirenEnabled = !sirenEnabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('alert_siren_enabled', sirenEnabled);
    if (!sirenEnabled) {
      sirenMuted = true;
    }
    _evaluateAudio();
    notifyListeners();
  }

  void dismissEmergency() {
    emergencyDismissed = true;
    sirenMuted = true;
    _evaluateAudio();
    notifyListeners();
  }

  void toggleTheme() async {
    isDarkMode = !isDarkMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('app_dark_mode', isDarkMode);
    notifyListeners();
  }
}
