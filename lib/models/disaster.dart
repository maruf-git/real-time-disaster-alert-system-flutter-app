class AppDisaster {
  final int id;
  final String name;

  AppDisaster({required this.id, required this.name});

  factory AppDisaster.fromJson(Map<String, dynamic> json) {
    return AppDisaster(id: json['id'], name: json['name'] ?? 'Unknown');
  }
}
