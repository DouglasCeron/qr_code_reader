import '../entities/product.dart';
import '../repositories/product_repository.dart';

class GetProductInfo {
  final ProductRepository repository;

  GetProductInfo(this.repository);

  Future<Product?> call(String barcode) async {
    if (barcode.isEmpty) {
      throw ArgumentError('Barcode cannot be empty');
    }
    
    return await repository.getProductByBarcode(barcode);
  }
}
