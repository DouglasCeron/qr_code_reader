import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/product.dart';
import '../blocs/product/product_bloc.dart';
import '../blocs/product/product_event.dart';
import '../blocs/product/product_state.dart';

abstract class ProductDetailsView {
  void showLoading();
  void showProduct(Product product);
  void showError(String message);
  void showProductSaved();
  void hideLoading();
}

class ProductDetailsPresenter {
  final ProductDetailsView view;
  late final ProductBloc _productBloc;

  ProductDetailsPresenter(this.view);

  void init(BuildContext context) {
    _productBloc = BlocProvider.of<ProductBloc>(context);
  }

  void fetchProductInfo(String barcode) {
    _productBloc.add(FetchProductInfo(barcode));
  }

  void saveProduct(Product product) {
    _productBloc.add(SaveProduct(product));
  }

  void clearProduct() {
    _productBloc.add(ClearProductInfo());
  }

  void handleProductState(ProductState state) {
    if (state is ProductLoading) {
      view.showLoading();
    } else if (state is ProductLoaded) {
      view.hideLoading();
      view.showProduct(state.product);
    } else if (state is ProductError) {
      view.hideLoading();
      view.showError(state.message);
    } else if (state is ProductSaved) {
      view.showProductSaved();
    }
  }
}
