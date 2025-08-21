import '../../../domain/entities/product.dart';

abstract class ProductEvent {}

class FetchProductInfo extends ProductEvent {
  final String barcode;
  
  FetchProductInfo(this.barcode);
}

class ClearProductInfo extends ProductEvent {}

class SaveProduct extends ProductEvent {
  final Product product;
  
  SaveProduct(this.product);
}
