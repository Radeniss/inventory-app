class InventoryItem {
  InventoryItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.description,
    required this.category,
    required this.createdAt,
  });

  final String id;
  String name;
  int quantity;
  String description;
  String category;
  final DateTime? createdAt;

  factory InventoryItem.fromMap(Map<String, dynamic> map) {
    final rawQuantity = map['quantity'];
    final parsedQuantity = rawQuantity is int
        ? rawQuantity
        : int.tryParse(rawQuantity?.toString() ?? '') ?? 0;
    final createdAtValue = map['created_at'];
    DateTime? parsedCreatedAt;
    if (createdAtValue is DateTime) {
      parsedCreatedAt = createdAtValue;
    } else if (createdAtValue != null) {
      parsedCreatedAt = DateTime.tryParse(createdAtValue.toString());
    }
    return InventoryItem(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      quantity: parsedQuantity,
      description: map['description']?.toString() ?? '',
      category: map['category']?.toString() ?? 'Umum',
      createdAt: parsedCreatedAt,
    );
  }

  Map<String, dynamic> toInsertMap() {
    return {
      'name': name,
      'quantity': quantity,
      'description': description,
      'category': category,
    };
  }
}
