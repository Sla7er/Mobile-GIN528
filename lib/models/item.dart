class Item {
  final String id;
  final String name;
  final DateTime expiry;
  final String location;
  final String barcode;

  Item({
    required this.id,
    required this.name,
    required this.expiry,
    required this.location,
    this.barcode = '',
  });

  // Item -> Map, so it can be saved as JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'expiry': expiry.toIso8601String(),
      'location': location,
      'barcode': barcode,
    };
  }

  // Map -> Item, when loading the saved JSON
  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: json['id'],
      name: json['name'],
      expiry: DateTime.parse(json['expiry']),
      location: json['location'],
      barcode: json['barcode'] ?? '',
    );
  }
}
