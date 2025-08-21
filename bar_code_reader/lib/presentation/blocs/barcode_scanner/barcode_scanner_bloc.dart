import 'package:flutter_bloc/flutter_bloc.dart';
import 'barcode_scanner_event.dart';
import 'barcode_scanner_state.dart';

class BarcodeScannerBloc extends Bloc<BarcodeScannerEvent, BarcodeScannerState> {
  BarcodeScannerBloc() : super(ScannerInitial()) {
    on<StartScanning>(_onStartScanning);
    on<StopScanning>(_onStopScanning);
    on<BarcodeDetected>(_onBarcodeDetected);
    on<ResetScanner>(_onResetScanner);
  }

  void _onStartScanning(StartScanning event, Emitter<BarcodeScannerState> emit) {
    emit(ScannerStarting());
    emit(ScannerReady());
  }

  void _onStopScanning(StopScanning event, Emitter<BarcodeScannerState> emit) {
    emit(ScannerStopped());
  }

  void _onBarcodeDetected(BarcodeDetected event, Emitter<BarcodeScannerState> emit) {
    emit(BarcodeScanned(event.barcode));
  }

  void _onResetScanner(ResetScanner event, Emitter<BarcodeScannerState> emit) {
    emit(ScannerReady());
  }
}
