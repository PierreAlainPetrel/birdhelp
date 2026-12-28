/// Personne qui signale un animal. L'API ne renvoie jamais l'email des autres.
class Helper {
  const Helper({this.firstName, this.lastName, this.email});

  final String? firstName;
  final String? lastName;
  final String? email;

  factory Helper.fromJson(Map<String, dynamic> json) =>
      Helper(firstName: json["FirstName"], lastName: json["LastName"]);

  Map<String, dynamic> toJson() => {
    "FirstName": firstName,
    "LastName": lastName,
    "Email": email,
  };
}
