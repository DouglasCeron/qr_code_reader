import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/barcode_scanner/barcode_scanner_bloc.dart';
import '../blocs/barcode_scanner/barcode_scanner_event.dart';
import '../blocs/barcode_scanner/barcode_scanner_state.dart';
import '../blocs/product/product_bloc.dart';
import '../blocs/product/product_event.dart';

abstract class BarcodeScannerView {
  void showScanning();
  void showScannerReady();
  void showBarcodeDetected(String barcode);
  void showScannerError(String message);
  void navigateToProductDetails(String barcode);
}

class BarcodeScannerPresenter {
  final BarcodeScannerView view;
  late final BarcodeScannerBloc _scannerBloc;
  late final ProductBloc _productBloc;

  BarcodeScannerPresenter(this.view);

  void init(BuildContext context) {
    _scannerBloc = BlocProvider.of<BarcodeScannerBloc>(context);
    _productBloc = BlocProvider.of<ProductBloc>(context);
  }

  void startScanning() {
    _scannerBloc.add(StartScanning());
  }

  void stopScanning() {
    _scannerBloc.add(StopScanning());
  }

  void onBarcodeDetected(String barcode) {
    _scannerBloc.add(BarcodeDetected(barcode));
    // Automatically fetch product information
    _productBloc.add(FetchProductInfo(barcode));
    view.navigateToProductDetails(barcode);
  }

  void resetScanner() {
    _scannerBloc.add(ResetScanner());
  }

  void handleScannerState(BarcodeScannerState state) {
    if (state is ScannerReady) {
      view.showScannerReady();
    } else if (state is ScannerScanning) {
      view.showScanning();
    } else if (state is BarcodeScanned) {
      view.showBarcodeDetected(state.barcode);
    } else if (state is ScannerError) {
      view.showScannerError(state.message);
    }
  }
}
