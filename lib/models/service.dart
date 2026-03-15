class Service {
  int? id;
  String name;
  double standardValue;

  Service({this.id, required this.name, required this.standardValue});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'standard_value': standardValue,
    };
  }

  factory Service.fromMap(Map<String, dynamic> map) {
    return Service(
      id: map['id'],
      name: map['name'],
      standardValue: map['standard_value']?.toDouble() ?? 0.0,
    );
  }
}
