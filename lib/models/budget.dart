class Budget {
  int? id;
  int clientId;
  double extraFees;
  double total;
  String createdAt;
  List<BudgetItem> items; // Not typically stored directly in SQLite Budget table, fetched via JOIN or separate query

  Budget({
    this.id,
    required this.clientId,
    required this.extraFees,
    required this.total,
    required this.createdAt,
    this.items = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'client_id': clientId,
      'extra_fees': extraFees,
      'total': total,
      'created_at': createdAt,
    };
  }

  factory Budget.fromMap(Map<String, dynamic> map) {
    return Budget(
      id: map['id'],
      clientId: map['client_id'],
      extraFees: map['extra_fees']?.toDouble() ?? 0.0,
      total: map['total']?.toDouble() ?? 0.0,
      createdAt: map['created_at'],
    );
  }
}

class BudgetItem {
  int? id;
  int budgetId;
  String type; // 'service' or 'material'
  int itemId; // ID of the Service or Material
  double quantity;
  double unitPrice;
  // Transient fields for UI display
  String? itemName;
  String? itemUnit;

  BudgetItem({
    this.id,
    required this.budgetId,
    required this.type,
    required this.itemId,
    required this.quantity,
    required this.unitPrice,
    this.itemName,
    this.itemUnit,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'budget_id': budgetId,
      'type': type,
      'item_id': itemId,
      'quantity': quantity,
      'unit_price': unitPrice,
    };
  }

  factory BudgetItem.fromMap(Map<String, dynamic> map) {
    return BudgetItem(
      id: map['id'],
      budgetId: map['budget_id'],
      type: map['type'],
      itemId: map['item_id'],
      quantity: map['quantity']?.toDouble() ?? 0.0,
      unitPrice: map['unit_price']?.toDouble() ?? 0.0,
    );
  }
}
