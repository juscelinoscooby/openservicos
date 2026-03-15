class Checklist {
  int? id;
  int clientId;
  String equipmentName;
  String equipmentLocation;
  String observations;
  String createdAt;
  List<ChecklistItem> items;

  Checklist({
    this.id,
    required this.clientId,
    required this.equipmentName,
    required this.equipmentLocation,
    required this.observations,
    required this.createdAt,
    this.items = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'client_id': clientId,
      'equipment_name': equipmentName,
      'equipment_location': equipmentLocation,
      'observations': observations,
      'created_at': createdAt,
    };
  }

  factory Checklist.fromMap(Map<String, dynamic> map) {
    return Checklist(
      id: map['id'],
      clientId: map['client_id'],
      equipmentName: map['equipment_name'] ?? 'N/A', // fallback para db antigo
      equipmentLocation: map['equipment_location'] ?? 'N/A',
      observations: map['observations'],
      createdAt: map['created_at'],
    );
  }
}

class ChecklistItem {
  int? id;
  int checklistId;
  String description;
  bool isOk;

  ChecklistItem({
    this.id,
    required this.checklistId,
    required this.description,
    required this.isOk,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'checklist_id': checklistId,
      'description': description,
      'is_ok': isOk ? 1 : 0,
    };
  }

  factory ChecklistItem.fromMap(Map<String, dynamic> map) {
    return ChecklistItem(
      id: map['id'],
      checklistId: map['checklist_id'],
      description: map['description'],
      isOk: map['is_ok'] == 1,
    );
  }
}
