import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../services/remote_catalog_service.dart';

class BeforeAfterSlider extends StatefulWidget {
  final File? beforeFile;
  final File? afterFile;
  final String? demoAssetPath;
  final double height;
  final bool autoAnimateDemo;
  final String demoTitle;
  final String demoSubtitle;

  const BeforeAfterSlider({
    super.key,
    this.beforeFile,
    this.afterFile,
    this.demoAssetPath,
    this.height = 245,
    this.autoAnimateDemo = false,
    this.demoTitle = 'Enhance',
    this.demoSubtitle = 'Improve photo quality to 4K HD',
  });

  @override
  State<BeforeAfterSlider> createState() => _BeforeAfterSliderState();
}

class _BeforeAfterSliderState extends State<BeforeAfterSlider> {
  double _splitPosition = 0.50;
  bool _userDragging = false;
  bool _movingRight = true;
  Timer? _demoTimer;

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
                  if (isDemoMode && widget.demoTitle.isNotEmpty)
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.demoTitle,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            if (widget.demoSubtitle.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                widget.demoSubtitle,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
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

  Widget _buildBaseDemoImage() {
    final asset = widget.demoAssetPath ?? 'assets/images/p1.jpg';
    final liveList = RemoteCatalogService.liveImageUrls;
    if (widget.demoAssetPath == null && liveList.isNotEmpty) {
      return Image.network(
        liveList.first,
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        errorBuilder: (_, __, ___) => Image.asset(
          asset,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          errorBuilder: (_, __, ___) => Container(color: const Color(0xFF1F1F2E)),
        ),
      );
    }
    return Image.asset(
      asset,
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      errorBuilder: (_, __, ___) => Container(color: const Color(0xFF1F1F2E)),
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
        0.55, 0.35, 0.10, 0, -18,
        0.30, 0.55, 0.15, 0, -18,
        0.25, 0.35, 0.40, 0, -18,
        0, 0, 0, 1, 0,
      ]),
      child: _buildBaseDemoImage(),
    );
  }

  Widget _buildAfterLayer() {
    if (widget.afterFile != null && widget.afterFile!.existsSync()) {
      return Container(
        color: AppTheme.bgCardDark,
        child: Image.file(widget.afterFile!, fit: BoxFit.contain),
      );
    }
    return _buildBaseDemoImage();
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
