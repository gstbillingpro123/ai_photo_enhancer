import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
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

  static const String _demoPortraitUrl =
      'https://unsplash.com';

  @override
  void initState() {
    super.initState();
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
                              'AI Photo Studio',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 21,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Explore every 4K HD style of you',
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
    return ColorFiltered(
      colorFilter: const ColorFilter.matrix(<double>[
        0.33, 0.59, 0.11, 0, 0,
        0.33, 0.59, 0.11, 0, 0,
        0.33, 0.59, 0.11, 0, 0,
        0, 0, 0, 1, 0,
      ]),
      child: Image.network(
        _demoPortraitUrl,
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        errorBuilder: (_, __, ___) => Container(color: const Color(0xFF27272A)),
      ),
    );
  }

  Widget _buildAfterLayer() {
    if (widget.afterFile != null && widget.afterFile!.existsSync()) {
      return Container(
        color: AppTheme.bgCardDark,
        child: Image.file(widget.afterFile!, fit: BoxFit.contain),
      );
    }
    return Image.network(
      _demoPortraitUrl,
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      errorBuilder: (_, __, ___) => Container(
        decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
      ),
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
