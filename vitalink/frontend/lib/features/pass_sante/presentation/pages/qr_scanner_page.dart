import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'package:vitalink/features/pass_sante/presentation/widgets/qr_scanner_overlay.dart';

class QrScannerPage extends StatefulWidget {
  const QrScannerPage({super.key});

  @override
  State<QrScannerPage> createState() => _QrScannerPageState();
}

class _QrScannerPageState extends State<QrScannerPage>
    with SingleTickerProviderStateMixin {
  MobileScannerController? _scannerController;
  late AnimationController _scanAnimation;
  bool _flashOn = false;
  bool _scanningEnabled = true;

  @override
  void initState() {
    super.initState();
    _scannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
    );
    _scanAnimation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _scanAnimation.dispose();
    _scannerController?.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (!_scanningEnabled) return;
    final barcode = capture.barcodes.firstOrNull;
    if (barcode == null || barcode.rawValue == null) return;

    _scanningEnabled = false;
    HapticFeedback.lightImpact();

    final result = barcode.rawValue!;
    Navigator.of(context).pop(result);
  }

  void _toggleFlash() {
    setState(() => _flashOn = !_flashOn);
    _scannerController?.toggleTorch();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          MobileScanner(
            controller: _scannerController,
            onDetect: _onDetect,
          ),
          AnimatedBuilder(
            animation: _scanAnimation,
            builder: (context, child) {
              final size = MediaQuery.of(context).size;
              final viewfinderSize = size.shortestSide * 0.7;
              final top = (size.height - viewfinderSize) / 2;
              final scanMin = top + 8;
              final scanMax = top + viewfinderSize - 8;
              final scanLine =
                  scanMin + _scanAnimation.value * (scanMax - scanMin);

              return CustomPaint(
                size: size,
                painter: ScannerOverlayPainter(
                  scanLinePosition: scanLine,
                ),
              );
            },
          ),
          _buildTopBar(context),
          _buildBottomHint(),
        ],
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 8,
      left: 0,
      right: 0,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close, color: Colors.white, size: 28),
            ),
            const Spacer(),
            IconButton(
              onPressed: _toggleFlash,
              icon: Icon(
                _flashOn ? Icons.flash_on : Icons.flash_off,
                color: Colors.white,
                size: 28,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomHint() {
    return const Positioned(
      bottom: 80,
      left: 0,
      right: 0,
      child: Text(
        'Placez le QR Code dans le cadre',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Colors.white70,
          fontSize: 16,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
