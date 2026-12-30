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
    this.height = 265,
    this.autoAnimateDemo = false,
  });

  @override
  State<BeforeAfterSlider> createState() => _BeforeAfterSliderState();
}

class _BeforeAfterSliderState extends State<BeforeAfterSlider> {
  double _splitPosition = 0.5;
  bool _userDragging = false;
  bool _movingRight = true;
  Timer? _demoTimer;

  static Uint8List? _cachedDemoBefore;
  static Uint8List? _cachedDemoAfter;

  @override
  void initState() {
    super.initState();
    if (widget.beforeFile == null && widget.afterFile == null) {
      _generateRealisticPortraitDemo();
    }
    if (widget.autoAnimateDemo) {
      _demoTimer = Timer.periodic(const Duration(milliseconds: 35), (_) {
        if (!mounted || _userDragging) return;
        setState(() {
          if (_movingRight) {
            _splitPosition += 0.008;
            if (_splitPosition >= 0.82) _movingRight = false;
          } else {
            _splitPosition -= 0.008;
            if (_splitPosition <= 0.18) _movingRight = true;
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

  void _generateRealisticPortraitDemo() {
    if (_cachedDemoBefore != null && _cachedDemoAfter != null) return;

    const int w = 480;
    const int h = 320;
    final hd = img.Image(width: w, height: h);

    // Paint rich studio portrait illustration with hair, face, eyes, shoulders & neon rim light
    for (int y = 0; y < h; y++) {
      for (int x = 0; x < w; x++) {
        final nx = (x - w / 2) / (w / 2);
        final ny = (y - h / 2) / (h / 2);
        final dist = nx * nx + ny * ny;

        // Studio violet-pink bokeh background
        int r = (34 + (1 - dist.clamp(0.0, 1.0)) * 75 + (nx > 0 ? 45 : 0)).round().clamp(0, 255);
        int g = (18 + (1 - dist.clamp(0.0, 1.0)) * 28).round().clamp(0, 255);
        int b = (68 + (1 - dist.clamp(0.0, 1.0)) * 125).round().clamp(0, 255);

        // Shoulders / Jacket silhouette
        final shoulderDist = (nx * nx) / 0.42 + ((ny - 0.95) * (ny - 0.95)) / 0.35;
        if (shoulderDist < 1.0 && ny > 0.35) {
          r = 28;
          g = 32;
          b = 48;
        }

        // Neck
        if (nx.abs() < 0.13 && ny > 0.15 && ny < 0.55) {
          r = 212;
          g = 158;
          b = 128;
        }

        // Face oval with studio lighting
        final faceDist = (nx * nx) / 0.085 + ((ny + 0.08) * (ny + 0.08)) / 0.19;
        if (faceDist < 1.0) {
          final shade = (1.0 - faceDist * 0.25);
          r = (242 * shade).round().clamp(0, 255);
          g = (188 * shade).round().clamp(0, 255);
          b = (156 * shade).round().clamp(0, 255);
        }

        // Hair crown
        final hairDist = (nx * nx) / 0.105 + ((ny + 0.24) * (ny + 0.24)) / 0.16;
        if (hairDist < 1.0 && ny < -0.06) {
          r = 22;
          g = 20;
          b = 30;
        }

        // Eyes
        final leftEye = ((nx + 0.11) * (nx + 0.11)) / 0.0022 + ((ny + 0.11) * (ny + 0.11)) / 0.0014;
        final rightEye = ((nx - 0.11) * (nx - 0.11)) / 0.0022 + ((ny + 0.11) * (ny + 0.11)) / 0.0014;
        if (leftEye < 1.0 || rightEye < 1.0) {
          r = 25;
          g = 25;
          b = 35;
        }

        // Warm smile curve
        if (nx.abs() < 0.09 && (ny - 0.09).abs() < 0.015) {
          r = 195;
          g = 95;
          b = 105;
        }

        hd.setPixelRgba(x, y, r, g, b, 255);
      }
    }

    final sharpHd = img.adjustColor(hd, contrast: 1.18, saturation: 1.22);
    final blurryLowRes = img.gaussianBlur(img.grayscale(img.Image.from(hd)), radius: 7);

    _cachedDemoAfter = Uint8List.fromList(img.encodePng(sharpHd));
    _cachedDemoBefore = Uint8List.fromList(img.encodePng(blurryLowRes));
  }

  @override
  Widget build(BuildContext context) {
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
              border: Border.all(
                color: AppTheme.neonPurple.withValues(alpha: 0.45),
                width: 1.5,
              ),
              color: AppTheme.bgCardDark,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.neonPurple.withValues(alpha: 0.22),
                  blurRadius: 28,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _buildAfterLayer(),
                  ClipRect(
                    clipper: _LeftHalfClipper(widthFactor: _splitPosition),
                    child: _buildBeforeLayer(),
                  ),

                  // Top Floating Pills
                  Positioned(
                    top: 12,
                    left: 12,
                    child: _buildTag('BEFORE • BLUR', Colors.black.withValues(alpha: 0.72)),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: _buildTag('AFTER • 4K AI', AppTheme.neonPink.withValues(alpha: 0.92)),
                  ),

                  // Bottom Hint Pill
                  if (widget.beforeFile == null)
                    Positioned(
                      bottom: 10,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.65),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: const Text(
                            'Slide to Compare AI Restoration',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),

                  // Vertical Neon Divider
                  Positioned(
                    left: dividerX - 1.5,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      width: 3,
                      decoration: const BoxDecoration(
                        gradient: AppTheme.verticalGradient,
                      ),
                    ),
                  ),

                  // Glowing Drag Handle
                  Positioned(
                    left: dividerX - 21,
                    top: (widget.height / 2) - 21,
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppTheme.primaryGradient,
                        border: Border.all(color: Colors.white, width: 2.2),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.neonPink.withValues(alpha: 0.55),
                            blurRadius: 14,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.compare_arrows_rounded,
                        color: Colors.white,
                        size: 22,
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
      return Image.file(widget.beforeFile!, fit: BoxFit.cover);
    }
    if (_cachedDemoBefore != null) {
      return Image.memory(_cachedDemoBefore!, fit: BoxFit.cover, gaplessPlayback: true);
    }
    return Container(color: const Color(0xFF232526));
  }

  Widget _buildAfterLayer() {
    if (widget.afterFile != null && widget.afterFile!.existsSync()) {
      return Image.file(widget.afterFile!, fit: BoxFit.cover);
    }
    if (_cachedDemoAfter != null) {
      return Image.memory(_cachedDemoAfter!, fit: BoxFit.cover, gaplessPlayback: true);
    }
    return Container(color: const Color(0xFF2E1065));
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
          letterSpacing: 0.5,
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
