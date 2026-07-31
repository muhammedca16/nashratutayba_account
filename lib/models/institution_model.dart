class InstitutionModel {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String logoUrl;
  final String address;
  final String description;

  InstitutionModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.logoUrl,
    required this.address,
    required this.description,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'email': email,
      'logoUrl': logoUrl,
      'address': address,
      'description': description,
    };
  }

  factory InstitutionModel.fromMap(String id, Map<String, dynamic> map) {
    return InstitutionModel(
      id: id,
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      logoUrl: map['logoUrl'] ?? '',
      address: map['address'] ?? '',
      description: map['description'] ?? '',
    );
  }
}
