class ServiceMaterial {
  int? id;
  String name;
  String unit; // metro, kg, unidade
  double price;

  ServiceMaterial({this.id, required this.name, required this.unit, required this.price});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'unit': unit,
      'price': price,
    };
  }

  factory ServiceMaterial.fromMap(Map<String, dynamic> map) {
    return ServiceMaterial(
      id: map['id'],
      name: map['name'],
      unit: map['unit'],
      price: map['price']?.toDouble() ?? 0.0,
    );
  }
}
