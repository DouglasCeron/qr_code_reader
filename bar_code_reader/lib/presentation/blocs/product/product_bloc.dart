import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/get_product_info.dart';
import 'product_event.dart';
import 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final GetProductInfo getProductInfo;

  ProductBloc({required this.getProductInfo}) : super(ProductInitial()) {
    on<FetchProductInfo>(_onFetchProductInfo);
    on<ClearProductInfo>(_onClearProductInfo);
    on<SaveProduct>(_onSaveProduct);
  }

  Future<void> _onFetchProductInfo(
    FetchProductInfo event,
    Emitter<ProductState> emit,
  ) async {
    emit(ProductLoading());
    
    try {
      final product = await getProductInfo(event.barcode);
      
      if (product != null) {
        emit(ProductLoaded(product));
      } else {
        emit(ProductError('Product not found'));
      }
    } catch (e) {
      emit(ProductError('Failed to fetch product information: ${e.toString()}'));
    }
  }

  void _onClearProductInfo(
    ClearProductInfo event,
    Emitter<ProductState> emit,
  ) {
    emit(ProductInitial());
  }

  void _onSaveProduct(
    SaveProduct event,
    Emitter<ProductState> emit,
  ) {
    // Here you could implement local storage functionality
    emit(ProductSaved(event.product));
  }
}
