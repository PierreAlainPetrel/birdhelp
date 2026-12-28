class Animals {
  const Animals({required this.id, required this.color});

  final int id;
  final String color;

  factory Animals.fromJson(Map<String, dynamic> json) =>
      Animals(id: json["id"], color: json["color"] ?? "");
}
