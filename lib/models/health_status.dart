class HealthStatus {
  const HealthStatus({required this.id, required this.status});

  final int id;
  final String status;

  factory HealthStatus.fromJson(Map<String, dynamic> json) =>
      HealthStatus(id: json["id"], status: json["status"]);
}
