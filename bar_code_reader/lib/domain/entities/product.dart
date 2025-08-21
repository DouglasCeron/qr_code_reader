class Product {
  final String barcode;
  final String name;
  final String brand;
  final String? description;
  final String? imageUrl;
  final double? price;
  final String? currency;
  final String? category;
  final Map<String, dynamic>? additionalInfo;

  const Product({
    required this.barcode,
    required this.name,
    required this.brand,
    this.description,
    this.imageUrl,
    this.price,
    this.currency,
    this.category,
    this.additionalInfo,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Product && other.barcode == barcode;
  }

  @override
  int get hashCode => barcode.hashCode;

  @override
  String toString() {
    return 'Product(barcode: $barcode, name: $name, brand: $brand)';
  }
}
