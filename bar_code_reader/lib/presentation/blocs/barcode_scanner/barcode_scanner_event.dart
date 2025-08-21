abstract class BarcodeScannerEvent {}

class StartScanning extends BarcodeScannerEvent {}

class StopScanning extends BarcodeScannerEvent {}

class BarcodeDetected extends BarcodeScannerEvent {
  final String barcode;
  
  BarcodeDetected(this.barcode);
}

class ResetScanner extends BarcodeScannerEvent {}
