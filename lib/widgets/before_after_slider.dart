import 'dart:io';
import 'package:flutter/material.dart';
import '../config/app_theme.dart';

class BeforeAfterSlider extends StatefulWidget {
  final File? beforeFile;
  final File? afterFile;
  final double height;

  const BeforeAfterSlider({
    super.key,
    this.beforeFile,
    this.afterFile,
    this.height = 250,
  });

  @override
  State<BeforeAfterSlider> createState() => _BeforeAfterSliderState();
}

class _BeforeAfterSliderState extends State<BeforeAfterSlider> {
  double _splitPosition = 0.5;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final dividerX = width * _splitPosition;

        return GestureDetector(
          onHorizontalDragUpdate: (details) {
            setState(() {
              _splitPosition = (details.localPosition.dx / width).clamp(0.05, 0.95);
            });
          },
          onTapDown: (details) {
            setState(() {
              _splitPosition = (details.localPosition.dx / width).clamp(0.05, 0.95);
            });
          },
          child: Container(
            height: widget.height,
            width: width,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppTheme.borderSubtle, width: 1.5),
              color: AppTheme.bgCardDark,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.neonPurple.withValues(alpha: 0.16),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _buildAfterLayer(),
                  ClipRect(
                    clipper: _LeftHalfClipper(widthFactor: _splitPosition),
                    child: _buildBeforeLayer(),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: _buildTag('BEFORE', Colors.black.withValues(alpha: 0.65)),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: _buildTag('AFTER • AI HD', AppTheme.neonPurple.withValues(alpha: 0.9)),
                  ),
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
                  Positioned(
                    left: dividerX - 20,
                    top: (widget.height / 2) - 20,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppTheme.primaryGradient,
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.5),
                            blurRadius: 10,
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
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF232526), Color(0xFF414345)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.blur_on_rounded, size: 76, color: Colors.white.withValues(alpha: 0.35)),
            const SizedBox(height: 8),
            Text(
              'Low-Res / Blurry Portrait',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.55), fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAfterLayer() {
    if (widget.afterFile != null && widget.afterFile!.existsSync()) {
      return Image.file(widget.afterFile!, fit: BoxFit.cover);
    }
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF2E1065), Color(0xFF831843)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.14),
              ),
              child: const Icon(Icons.auto_awesome, size: 54, color: Colors.white),
            ),
            const SizedBox(height: 8),
            const Text(
              'Crystal Clear 4K AI Studio',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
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
          fontSize: 11,
          fontWeight: FontWeight.w700,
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
