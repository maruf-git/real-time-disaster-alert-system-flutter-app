class AppAlert {
  final int id;
  final int disasterId;
  final String disasterName;
  final int locationId;
  final String locationName;
  final String title;
  final String description;
  final String severity;
  final String source;
  final bool isActive;
  final DateTime createdAt;

  AppAlert({
    required this.id,
    required this.disasterId,
    required this.disasterName,
    required this.locationId,
    required this.locationName,
    required this.title,
    required this.description,
    required this.severity,
    required this.source,
    required this.isActive,
    required this.createdAt,
  });

  factory AppAlert.fromJson(Map<String, dynamic> json) {
    return AppAlert(
      id: json['id'],
      disasterId: json['disaster_id'] ?? 0,
      disasterName: json['disaster_name'] ?? 'Unknown',
      locationId: json['location_id'] ?? 0,
      locationName: json['location_name'] ?? 'Unknown',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      severity: json['severity'] ?? 'Medium',
      source: json['source'] ?? 'System',
      isActive: json['is_active'] == 1 || json['is_active'] == true,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at']).toLocal()
          : DateTime.now(),
    );
  }
}
