import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../models/product_model.dart';

class ProductRepositoryImpl implements ProductRepository {
  final http.Client httpClient;
  
  ProductRepositoryImpl({required this.httpClient});

  @override
  Future<Product?> getProductByBarcode(String barcode) async {
    try {
      // Try multiple APIs for product information
      Product? product;
      
      // Try OpenFoodFacts API first (great for food products)
      product = await _getFromOpenFoodFacts(barcode);
      if (product != null) return product;
      
      // Try UPCItemDB API (general products)
      product = await _getFromUPCItemDB(barcode);
      if (product != null) return product;
      
      // If no data found from APIs, return a basic product with just the barcode
      return ProductModel(
        barcode: barcode,
        name: 'Product not found',
        brand: 'Unknown',
        description: 'No product information available for this barcode.',
      );
      
    } catch (e) {
      // Log error in production you might want to use a proper logging solution
      debugPrint('Error fetching product: $e');
      return null;
    }
  }

  Future<Product?> _getFromOpenFoodFacts(String barcode) async {
    try {
      final response = await httpClient.get(
        Uri.parse('https://world.openfoodfacts.org/api/v0/product/$barcode.json'),
        headers: {'User-Agent': 'BarcodeReader/1.0'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 1 && data['product'] != null) {
          final productData = data['product'];
          
          return ProductModel(
            barcode: barcode,
            name: productData['product_name'] ?? productData['product_name_en'] ?? 'Unknown Product',
            brand: productData['brands'] ?? 'Unknown Brand',
            description: productData['ingredients_text'] ?? productData['description'],
            imageUrl: productData['image_url'] ?? productData['image_front_url'],
            category: productData['categories'] ?? productData['main_category'],
            additionalInfo: {
              'source': 'OpenFoodFacts',
              'nutrition_grade': productData['nutrition_grade_fr'],
              'ingredients': productData['ingredients_text'],
              'allergens': productData['allergens'],
              'raw_data': productData,
            },
          );
        }
      }
    } catch (e) {
      debugPrint('OpenFoodFacts API error: $e');
    }
    return null;
  }

  Future<Product?> _getFromUPCItemDB(String barcode) async {
    try {
      final response = await httpClient.get(
        Uri.parse('https://api.upcitemdb.com/prod/trial/lookup?upc=$barcode'),
        headers: {'User-Agent': 'BarcodeReader/1.0'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['code'] == 'OK' && data['items'] != null && data['items'].isNotEmpty) {
          final item = data['items'][0];
          
          return ProductModel(
            barcode: barcode,
            name: item['title'] ?? 'Unknown Product',
            brand: item['brand'] ?? 'Unknown Brand',
            description: item['description'],
            imageUrl: item['images']?.isNotEmpty == true ? item['images'][0] : null,
            category: item['category'],
            additionalInfo: {
              'source': 'UPCItemDB',
              'raw_data': item,
            },
          );
        }
      }
    } catch (e) {
      debugPrint('UPCItemDB API error: $e');
    }
    return null;
  }
}
