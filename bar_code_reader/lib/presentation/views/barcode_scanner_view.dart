import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../blocs/barcode_scanner/barcode_scanner_bloc.dart';
import '../blocs/barcode_scanner/barcode_scanner_state.dart';
import '../presenters/barcode_scanner_presenter.dart';
import 'product_details_view.dart';

class BarcodeScannerScreen extends StatefulWidget {
  const BarcodeScannerScreen({super.key});

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen>
    implements BarcodeScannerView {
  late BarcodeScannerPresenter _presenter;
  late MobileScannerController _controller;
  bool _isScanning = true;
  String? _lastScannedBarcode;

  @override
  void initState() {
    super.initState();
    _presenter = BarcodeScannerPresenter(this);
    _controller = MobileScannerController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _presenter.init(context);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Barcode Scanner'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            onPressed: _controller.toggleTorch,
            icon: ValueListenableBuilder(
              valueListenable: _controller.torchState,
              builder: (context, state, child) {
                switch (state) {
                  case TorchState.off:
                    return const Icon(Icons.flash_off, color: Colors.grey);
                  case TorchState.on:
                    return const Icon(Icons.flash_on, color: Colors.yellow);
                }
              },
            ),
          ),
          IconButton(
            onPressed: _controller.switchCamera,
            icon: ValueListenableBuilder(
              valueListenable: _controller.cameraFacingState,
              builder: (context, state, child) {
                switch (state) {
                  case CameraFacing.front:
                    return const Icon(Icons.camera_front);
                  case CameraFacing.back:
                    return const Icon(Icons.camera_rear);
                }
              },
            ),
          ),
        ],
      ),
      body: BlocListener<BarcodeScannerBloc, BarcodeScannerState>(
        listener: (context, state) {
          _presenter.handleScannerState(state);
        },
        child: Stack(
          children: [
            MobileScanner(
              controller: _controller,
              onDetect: _onBarcodeDetected,
            ),
            _buildOverlay(),
            _buildBottomSheet(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _toggleScanning,
        child: Icon(_isScanning ? Icons.pause : Icons.play_arrow),
      ),
    );
  }

  Widget _buildOverlay() {
    return Container(
      decoration: ShapeDecoration(
        shape: ScannerOverlayShape(),
      ),
    );
  }

  Widget _buildBottomSheet() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.7),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Position the barcode within the frame',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            if (_lastScannedBarcode != null)
              Text(
                'Last scanned: $_lastScannedBarcode',
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
          ],
        ),
      ),
    );
  }

  void _onBarcodeDetected(BarcodeCapture capture) {
    if (!_isScanning) return;

    final barcode = capture.barcodes.first.rawValue;
    if (barcode != null && barcode != _lastScannedBarcode) {
      setState(() {
        _lastScannedBarcode = barcode;
        _isScanning = false;
      });
      
      // Haptic feedback
      HapticFeedback.selectionClick();
      
      _presenter.onBarcodeDetected(barcode);
    }
  }

  void _toggleScanning() {
    setState(() {
      _isScanning = !_isScanning;
    });
    
    if (_isScanning) {
      _presenter.resetScanner();
    } else {
      _presenter.stopScanning();
    }
  }

  @override
  void showScanning() {
    // Already handled by UI state
  }

  @override
  void showScannerReady() {
    setState(() {
      _isScanning = true;
    });
  }

  @override
  void showBarcodeDetected(String barcode) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Barcode detected: $barcode'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void showScannerError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Scanner error: $message'),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  void navigateToProductDetails(String barcode) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ProductDetailsScreen(barcode: barcode),
      ),
    ).then((_) {
      // Reset scanner when returning from product details
      setState(() {
        _isScanning = true;
        _lastScannedBarcode = null;
      });
      _presenter.resetScanner();
    });
  }
}

class ScannerOverlayShape extends ShapeBorder {
  const ScannerOverlayShape();

  @override
  EdgeInsetsGeometry get dimensions => const EdgeInsets.all(10);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return Path()..addRect(Rect.fromLTRB(50, 200, rect.width - 50, rect.height - 200));
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    return Path()..addRect(rect);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    const double scanAreaWidth = 300.0;
    const double scanAreaHeight = 200.0;
    final double left = (rect.width - scanAreaWidth) / 2;
    final double top = (rect.height - scanAreaHeight) / 2;
    final Rect scanArea = Rect.fromLTWH(left, top, scanAreaWidth, scanAreaHeight);

    // Draw the overlay
    final Paint backgroundPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.5)
      ..style = PaintingStyle.fill;

    // Draw background excluding scan area
    final Path backgroundPath = Path()
      ..addRect(rect)
      ..addRect(scanArea)
      ..fillType = PathFillType.evenOdd;

    canvas.drawPath(backgroundPath, backgroundPaint);

    // Draw corner lines
    final Paint cornerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    const double cornerLength = 30.0;

    // Top-left corner
    canvas.drawLine(
      Offset(scanArea.left, scanArea.top + cornerLength),
      Offset(scanArea.left, scanArea.top),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(scanArea.left, scanArea.top),
      Offset(scanArea.left + cornerLength, scanArea.top),
      cornerPaint,
    );

    // Top-right corner
    canvas.drawLine(
      Offset(scanArea.right - cornerLength, scanArea.top),
      Offset(scanArea.right, scanArea.top),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(scanArea.right, scanArea.top),
      Offset(scanArea.right, scanArea.top + cornerLength),
      cornerPaint,
    );

    // Bottom-left corner
    canvas.drawLine(
      Offset(scanArea.left, scanArea.bottom - cornerLength),
      Offset(scanArea.left, scanArea.bottom),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(scanArea.left, scanArea.bottom),
      Offset(scanArea.left + cornerLength, scanArea.bottom),
      cornerPaint,
    );

    // Bottom-right corner
    canvas.drawLine(
      Offset(scanArea.right - cornerLength, scanArea.bottom),
      Offset(scanArea.right, scanArea.bottom),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(scanArea.right, scanArea.bottom),
      Offset(scanArea.right, scanArea.bottom - cornerLength),
      cornerPaint,
    );
  }

  @override
  ShapeBorder scale(double t) => this;
}
