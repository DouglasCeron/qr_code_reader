import '../../domain/entities/product.dart';

class ProductModel extends Product {
  const ProductModel({
    required super.barcode,
    required super.name,
    required super.brand,
    super.description,
    super.imageUrl,
    super.price,
    super.currency,
    super.category,
    super.additionalInfo,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      barcode: json['barcode'] ?? json['ean'] ?? json['gtin'] ?? '',
      name: json['product_name'] ?? json['name'] ?? json['title'] ?? 'Unknown Product',
      brand: json['brand'] ?? json['brands'] ?? json['manufacturer'] ?? 'Unknown Brand',
      description: json['description'] ?? json['product_description'],
      imageUrl: json['image_url'] ?? json['image'] ?? json['images']?[0],
      price: _parsePrice(json['price']),
      currency: json['currency'] ?? json['price_currency'],
      category: json['category'] ?? json['categories'],
      additionalInfo: {
        'source': json['source'] ?? 'unknown',
        'raw_data': json,
      },
    );
  }

  static double? _parsePrice(dynamic price) {
    if (price == null) return null;
    if (price is double) return price;
    if (price is int) return price.toDouble();
    if (price is String) {
      // Remove currency symbols and parse
      final cleanPrice = price.replaceAll(RegExp(r'[^\d.,]'), '');
      return double.tryParse(cleanPrice.replaceAll(',', '.'));
    }
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'barcode': barcode,
      'name': name,
      'brand': brand,
      'description': description,
      'image_url': imageUrl,
      'price': price,
      'currency': currency,
      'category': category,
      'additional_info': additionalInfo,
    };
  }

  ProductModel copyWith({
    String? barcode,
    String? name,
    String? brand,
    String? description,
    String? imageUrl,
    double? price,
    String? currency,
    String? category,
    Map<String, dynamic>? additionalInfo,
  }) {
    return ProductModel(
      barcode: barcode ?? this.barcode,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      price: price ?? this.price,
      currency: currency ?? this.currency,
      category: category ?? this.category,
      additionalInfo: additionalInfo ?? this.additionalInfo,
    );
  }
}
