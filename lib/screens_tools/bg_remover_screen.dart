import 'dart:io';
import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../config/app_theme.dart';
import '../models/ai_tool_model.dart';
import '../providers/app_state_provider.dart';
import '../services/image_processor_service.dart';

class BgRemoverScreen extends StatefulWidget {
  final File initialImage;

  const BgRemoverScreen({super.key, required this.initialImage});

  @override
  State<BgRemoverScreen> createState() => _BgRemoverScreenState();
}

class _BgRemoverScreenState extends State<BgRemoverScreen> {
  File? _processedFile;
  bool _isProcessing = true;
  bool _isSaving = false;
  double _precision = 0.50;
  int _selectedBgColor = 0x00000000;

  static const List<Map<String, dynamic>> _bgColors = [
    {'label': 'Transparent', 'color': 0x00000000},
    {'label': 'Pure White', 'color': 0xFFFFFFFF},
    {'label': 'Passport Blue', 'color': 0xFF1D4ED8},
    {'label': 'Sky Cyan', 'color': 0xFF0EA5E9},
    {'label': 'Royal Navy', 'color': 0xFF1E3A8A},
    {'label': 'Crimson Red', 'color': 0xFFDC2626},
    {'label': 'Soft Pink', 'color': 0xFFF43F5E},
  ];

  @override
  void initState() {
    super.initState();
    _runCutout(countUsage: true);
  }

  Future<void> _runCutout({bool countUsage = false}) async {
    setState(() => _isProcessing = true);
    final appState = context.read<AppStateProvider>();

    try {
      final result = await ImageProcessorService.processImage(
        inputFile: widget.initialImage,
        toolType: AiToolType.bgRemove,
        intensity: _precision,
        isProUser: appState.isProUser,
        bgColorValue: _selectedBgColor,
      );
      if (countUsage) {
        await appState.recordCompletedEdit(
          imagePath: result.path,
          toolUsed: 'BG Remove',
        );
      }
      if (!mounted) return;
      setState(() {
        _processedFile = result;
        _isProcessing = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Cutout error: $e'), backgroundColor: AppTheme.errorRed),
      );
    }
  }

  Future<void> _exportImage() async {
    final target = _processedFile ?? widget.initialImage;
    setState(() => _isSaving = true);
    try {
      await Gal.putImage(target.path);
      if (!mounted) return;
      setState(() => _isSaving = false);
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppTheme.bgCardDark,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: AppTheme.successGreen),
              SizedBox(width: 8),
              Text('Saved to Gallery!'),
            ],
          ),
          content: const Text(
            'Your cutout photo has been saved to your Phone Gallery in HD.',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                Share.shareXFiles([XFile(target.path)]);
              },
              child: const Text('Share', style: TextStyle(color: AppTheme.neonCyan)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.neonPink),
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Done', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      // Fallback share if gallery permission restricted
      await Share.shareXFiles([XFile(target.path)], text: 'Save Cutout Image');
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeColorObj = _bgColors.firstWhere(
      (c) => c['color'] == _selectedBgColor,
      orElse: () => _bgColors.first,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Background Remover'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
          child: Column(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppTheme.bgCardDark,
                      border: Border.all(color: Colors.white12),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CustomPaint(painter: _CheckerboardPainter()),
                        if (_processedFile != null)
                          Image.file(_processedFile!, fit: BoxFit.contain)
                        else
                          Image.file(widget.initialImage, fit: BoxFit.contain),
                        if (_isProcessing)
                          Container(
                            color: Colors.black.withValues(alpha: 0.55),
                            child: const Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircularProgressIndicator(color: AppTheme.neonCyan),
                                  SizedBox(height: 12),
                                  Text(
                                    'AI Removing Background...',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Replace Background Backdrop',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.bgCardElevated,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      activeColorObj['label'] as String,
                      style: const TextStyle(
                        color: AppTheme.neonPink,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              SizedBox(
                height: 46,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _bgColors.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final item = _bgColors[index];
                    final int colVal = item['color'] as int;
                    final bool isSelected = colVal == _selectedBgColor;
                    return GestureDetector(
                      onTap: () {
                        setState(() => _selectedBgColor = colVal);
                        _runCutout();
                      },
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colVal == 0x00000000 ? AppTheme.bgCardElevated : Color(colVal),
                          border: Border.all(
                            color: isSelected ? AppTheme.neonPink : Colors.white24,
                            width: isSelected ? 3 : 1.5,
                          ),
                        ),
                        child: colVal == 0x00000000
                            ? const Icon(Icons.grid_on_rounded, color: Colors.white70, size: 20)
                            : null,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.bgCardDark,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.borderSubtle),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Cutout Edge Precision',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                        ),
                        Text(
                          '${(_precision * 100).round()}%',
                          style: const TextStyle(color: AppTheme.neonCyan, fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                    Slider(
                      value: _precision,
                      min: 0.1,
                      max: 0.95,
                      activeColor: AppTheme.neonCyan,
                      onChanged: (v) => setState(() => _precision = v),
                      onChangeEnd: (_) => _runCutout(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.neonCyan,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: (_isProcessing || _isSaving) ? null : _exportImage,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                        )
                      : const Icon(Icons.download_rounded, color: Colors.black),
                  label: Text(
                    _isSaving ? 'Saving to Gallery...' : 'Export Transparent PNG',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckerboardPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const double cell = 14.0;
    final p1 = Paint()..color = const Color(0xFF181822);
    final p2 = Paint()..color = const Color(0xFF222230);

    for (double y = 0; y < size.height; y += cell) {
      for (double x = 0; x < size.width; x += cell) {
        final bool alt = ((x ~/ cell) + (y ~/ cell)) % 2 == 0;
        canvas.drawRect(Rect.fromLTWH(x, y, cell, cell), alt ? p1 : p2);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
