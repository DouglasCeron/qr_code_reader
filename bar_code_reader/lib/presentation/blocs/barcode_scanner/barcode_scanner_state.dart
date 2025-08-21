abstract class BarcodeScannerState {}

class ScannerInitial extends BarcodeScannerState {}

class ScannerStarting extends BarcodeScannerState {}

class ScannerReady extends BarcodeScannerState {}

class ScannerScanning extends BarcodeScannerState {}

class BarcodeScanned extends BarcodeScannerState {
  final String barcode;
  
  BarcodeScanned(this.barcode);
}

class ScannerError extends BarcodeScannerState {
  final String message;
  
  ScannerError(this.message);
}

class ScannerStopped extends BarcodeScannerState {}
