class Categories {
  const Categories({required this.id, required this.name});

  final int id;
  final String name;

  factory Categories.fromJson(Map<String, dynamic> json) =>
      Categories(id: json["id"], name: json["name"]);
}
