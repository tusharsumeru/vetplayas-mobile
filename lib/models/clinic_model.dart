class Clinic {
  final String id;
  final String name;
  final List<String> clinicServices;

  Clinic({
    required this.id,
    required this.name,
    required this.clinicServices,
  });

  factory Clinic.fromJson(Map<String, dynamic> json) {
    return Clinic(
      id: json['_id'],
      name: json['clinic_name'],
      clinicServices: json['clinic_services'] != null
          ? List<String>.from(json['clinic_services'])
          : [],
    );
  }
}
