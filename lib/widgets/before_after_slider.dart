import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import '../config/app_theme.dart';

class BeforeAfterSlider extends StatefulWidget {
  final File? beforeFile;
  final File? afterFile;
  final double height;
  final bool autoAnimateDemo;

  const BeforeAfterSlider({
    super.key,
    this.beforeFile,
    this.afterFile,
    this.height = 240,
    this.autoAnimateDemo = false,
  });

  @override
  State<BeforeAfterSlider> createState() => _BeforeAfterSliderState();
}

class _BeforeAfterSliderState extends State<BeforeAfterSlider> {
  double _splitPosition = 0.52;
  bool _userDragging = false;
  bool _movingRight = true;
  Timer? _demoTimer;

  static Uint8List? _hdBytes;
  static Uint8List? _blurBytes;

  @override
  void initState() {
    super.initState();
    _ensureDemoImages();
    if (widget.autoAnimateDemo) {
      _demoTimer = Timer.periodic(const Duration(milliseconds: 35), (_) {
        if (!mounted || _userDragging) return;
        setState(() {
          if (_movingRight) {
            _splitPosition += 0.007;
            if (_splitPosition >= 0.80) _movingRight = false;
          } else {
            _splitPosition -= 0.007;
            if (_splitPosition <= 0.20) _movingRight = true;
          }
        });
      });
    }
  }

  @override
  void dispose() {
    _demoTimer?.cancel();
    super.dispose();
  }

  void _ensureDemoImages() {
    if (_hdBytes != null && _blurBytes != null) return;
    const int w = 480;
    const int h = 320;
    final hd = img.Image(width: w, height: h);
    for (int y = 0; y < h; y++) {
      final ty = y / h;
      for (int x = 0; x < w; x++) {
        final nx = (x - w / 2) / (w / 2);
        final ny = (y - h / 2) / (h / 2);
        int r = (48 + (1 - ty) * 95 + (nx > 0 ? 55 : 0)).round().clamp(0, 255);
        int g = (24 + (1 - ty) * 45).round().clamp(0, 255);
        int b = (92 + ty * 110).round().clamp(0, 255);

        final shoulder = (nx * nx) / 0.45 + ((ny - 0.92) * (ny - 0.92)) / 0.34;
        if (shoulder < 1.0 && ny > 0.35) {
          r = 32;
          g = 36;
          b = 58;
        }
        if (nx.abs() < 0.12 && ny > 0.15 && ny < 0.55) {
          r = 216;
          g = 162;
          b = 132;
        }
        final face = (nx * nx) / 0.09 + ((ny + 0.07) * (ny + 0.07)) / 0.19;
        if (face < 1.0) {
          final shade = 1.0 - face * 0.22;
          r = (246 * shade).round().clamp(0, 255);
          g = (194 * shade).round().clamp(0, 255);
          b = (162 * shade).round().clamp(0, 255);
        }
        final hair = (nx * nx) / 0.11 + ((ny + 0.24) * (ny + 0.24)) / 0.16;
        if (hair < 1.0 && ny < -0.05) {
          r = 24;
          g = 22;
          b = 34;
        }
        final eyeL = ((nx + 0.11) * (nx + 0.11)) / 0.0022 + ((ny + 0.10) * (ny + 0.10)) / 0.0014;
        final eyeR = ((nx - 0.11) * (nx - 0.11)) / 0.0022 + ((ny + 0.10) * (ny + 0.10)) / 0.0014;
        if (eyeL < 1.0 || eyeR < 1.0) {
          r = 20;
          g = 20;
          b = 30;
        }
        if (nx.abs() < 0.09 && (ny - 0.09).abs() < 0.015) {
          r = 202;
          g = 92;
          b = 104;
        }
        hd.setPixelRgba(x, y, r, g, b, 255);
      }
    }
    final blur = img.gaussianBlur(img.grayscale(img.Image.from(hd)), radius: 6);
    _hdBytes = Uint8List.fromList(img.encodePng(hd));
    _blurBytes = Uint8List.fromList(img.encodePng(blur));
  }

  @override
  Widget build(BuildContext context) {
    final isDemoMode = widget.beforeFile == null && widget.afterFile == null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final dividerX = width * _splitPosition;

        return GestureDetector(
          onHorizontalDragStart: (_) => setState(() => _userDragging = true),
          onHorizontalDragEnd: (_) => setState(() => _userDragging = false),
          onHorizontalDragUpdate: (details) {
            setState(() {
              _splitPosition = (details.localPosition.dx / width).clamp(0.05, 0.95);
            });
          },
          onTapDown: (details) {
            setState(() {
              _userDragging = true;
              _splitPosition = (details.localPosition.dx / width).clamp(0.05, 0.95);
            });
          },
          child: Container(
            height: widget.height,
            width: width,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white12, width: 1.2),
              color: AppTheme.bgCardDark,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(23),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _buildAfterLayer(),
                  ClipRect(
                    clipper: _LeftHalfClipper(widthFactor: _splitPosition),
                    child: _buildBeforeLayer(),
                  ),
                  if (isDemoMode)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(16, 28, 16, 14),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.85),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Enhance',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Improve photo quality to 4K HD',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (!isDemoMode) ...[
                    Positioned(
                      top: 12,
                      left: 12,
                      child: _buildTag('BEFORE', Colors.black.withValues(alpha: 0.68)),
                    ),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: _buildTag('AFTER • 4K AI', AppTheme.neonPink.withValues(alpha: 0.9)),
                    ),
                  ],
                  Positioned(
                    left: dividerX - 1,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      width: 2,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                  Positioned(
                    left: dividerX - 18,
                    top: (widget.height / 2) - 18,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black.withValues(alpha: 0.65),
                        border: Border.all(color: Colors.white, width: 1.8),
                      ),
                      child: const Icon(
                        Icons.compare_arrows_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBeforeLayer() {
    if (widget.beforeFile != null && widget.beforeFile!.existsSync()) {
      return Container(
        color: AppTheme.bgCardDark,
        child: Image.file(widget.beforeFile!, fit: BoxFit.contain),
      );
    }
    return Image.asset(
      'assets/images/p1.jpg',
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      errorBuilder: (_, __, ___) => _blurBytes != null
          ? Image.memory(_blurBytes!, fit: BoxFit.cover, gaplessPlayback: true)
          : Container(color: const Color(0xFF27272A)),
    );
  }

  Widget _buildAfterLayer() {
    if (widget.afterFile != null && widget.afterFile!.existsSync()) {
      return Container(
        color: AppTheme.bgCardDark,
        child: Image.file(widget.afterFile!, fit: BoxFit.contain),
      );
    }
    return Image.asset(
      'assets/images/p1.jpg',
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      errorBuilder: (_, __, ___) => _hdBytes != null
          ? Image.memory(_hdBytes!, fit: BoxFit.cover, gaplessPlayback: true)
          : Container(decoration: const BoxDecoration(gradient: AppTheme.primaryGradient)),
    );
  }

  Widget _buildTag(String text, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _LeftHalfClipper extends CustomClipper<Rect> {
  final double widthFactor;
  _LeftHalfClipper({required this.widthFactor});

  @override
  Rect getClip(Size size) {
    return Rect.fromLTRB(0, 0, size.width * widthFactor, size.height);
  }

  @override
  bool shouldReclip(covariant _LeftHalfClipper oldClipper) {
    return oldClipper.widthFactor != widthFactor;
  }
}
