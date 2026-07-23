class InstitutionModel {
  final String id;
  final String name;
  final String phone;
  final String email;

  InstitutionModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'email': email,
    };
  }

  factory InstitutionModel.fromMap(
    String id,
    Map<String, dynamic> map,
  ) {
    return InstitutionModel(
      id: id,
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
    );
  }
}