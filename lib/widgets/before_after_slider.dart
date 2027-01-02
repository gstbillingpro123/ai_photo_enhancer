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
  final bool cycleHeroSlides;
  final String demoTitle;
  final String demoSubtitle;

  const BeforeAfterSlider({
    super.key,
    this.beforeFile,
    this.afterFile,
    this.demoAssetPath,
    this.height = 245,
    this.autoAnimateDemo = false,
    this.cycleHeroSlides = false,
    this.demoTitle = 'Enhance',
    this.demoSubtitle = 'Improve photo quality',
  });

  @override
  State<BeforeAfterSlider> createState() => _BeforeAfterSliderState();
}

class _BeforeAfterSliderState extends State<BeforeAfterSlider> {
  double _splitPosition = 0.50;
  bool _userDragging = false;
  bool _movingRight = true;
  Timer? _demoTimer;
  int _heroIndex = 0;

  static const List<Map<String, String>> _heroSlides = [
    {
      'title': 'Enhance',
      'sub': 'Improve photo quality',
      'asset': 'assets/images/p1.jpg',
    },
    {
      'title': 'AI Filters',
      'sub': 'Explore every style of you',
      'asset': 'assets/images/p3.jpg',
    },
    {
      'title': 'AI Portraits',
      'sub': 'Studio quality portraits in 1-tap',
      'asset': 'assets/images/p2.jpg',
    },
    {
      'title': 'AI Videos',
      'sub': 'Bring your photos to life',
      'asset': 'assets/images/p4.jpg',
    },
  ];

  @override
  void initState() {
    super.initState();
    if (widget.autoAnimateDemo) {
      int tick = 0;
      _demoTimer = Timer.periodic(const Duration(milliseconds: 35), (_) {
        if (!mounted || _userDragging) return;
        tick++;
        setState(() {
          if (_movingRight) {
            _splitPosition += 0.008;
            if (_splitPosition >= 0.82) _movingRight = false;
          } else {
            _splitPosition -= 0.008;
            if (_splitPosition <= 0.18) _movingRight = true;
          }
          if (widget.cycleHeroSlides && tick % 110 == 0) {
            _heroIndex = (_heroIndex + 1) % _heroSlides.length;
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
    final currentSlide = _heroSlides[_heroIndex];
    final activeTitle = widget.cycleHeroSlides ? currentSlide['title']! : widget.demoTitle;
    final activeSub = widget.cycleHeroSlides ? currentSlide['sub']! : widget.demoSubtitle;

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
                  _buildAfterLayer(currentSlide['asset']!),
                  ClipRect(
                    clipper: _LeftHalfClipper(widthFactor: _splitPosition),
                    child: _buildBeforeLayer(currentSlide['asset']!),
                  ),
                  if (isDemoMode && activeTitle.isNotEmpty)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(16, 32, 16, 14),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.88),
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
                              activeTitle,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 23,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            if (activeSub.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                activeSub,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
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
                      color: Colors.white.withValues(alpha: 0.92),
                    ),
                  ),
                  Positioned(
                    left: dividerX - 17,
                    top: (widget.height.isFinite ? (widget.height / 2) - 17 : 110),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black.withValues(alpha: 0.60),
                        border: Border.all(color: Colors.white, width: 1.6),
                      ),
                      child: const Icon(
                        Icons.compare_arrows_rounded,
                        color: Colors.white,
                        size: 18,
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

  Widget _buildBaseDemoImage(String slideAsset) {
    final asset = widget.demoAssetPath ?? slideAsset;
    final liveList = RemoteCatalogService.liveImageUrls;
    if (widget.demoAssetPath == null && liveList.isNotEmpty) {
      return Image.network(
        liveList[_heroIndex % liveList.length],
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

  Widget _buildBeforeLayer(String slideAsset) {
    if (widget.beforeFile != null && widget.beforeFile!.existsSync()) {
      return Container(
        color: AppTheme.bgCardDark,
        child: Image.file(widget.beforeFile!, fit: BoxFit.contain),
      );
    }
    return ColorFiltered(
      colorFilter: const ColorFilter.matrix(<double>[
        0.35, 0.35, 0.30, 0, -15,
        0.35, 0.35, 0.30, 0, -15,
        0.35, 0.35, 0.30, 0, -15,
        0, 0, 0, 1, 0,
      ]),
      child: _buildBaseDemoImage(slideAsset),
    );
  }

  Widget _buildAfterLayer(String slideAsset) {
    if (widget.afterFile != null && widget.afterFile!.existsSync()) {
      return Container(
        color: AppTheme.bgCardDark,
        child: Image.file(widget.afterFile!, fit: BoxFit.contain),
      );
    }
    return _buildBaseDemoImage(slideAsset);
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
