import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../models/ai_tool_model.dart';
import '../models/creation_item.dart';
import '../providers/app_state_provider.dart';
import '../services/image_processor_service.dart';
import '../widgets/gradient_button.dart';
import 'result_preview_screen.dart';

class BgRemoverScreen extends StatefulWidget {
  final File initialImage;

  const BgRemoverScreen({super.key, required this.initialImage});

  @override
  State<BgRemoverScreen> createState() => _BgRemoverScreenState();
}

class _BgRemoverScreenState extends State<BgRemoverScreen> {
  double _edgeSensitivity = 0.55;
  int _selectedBgColor = 0x00000000;
  File? _cutoutFile;
  bool _isProcessing = false;

  final List<Map<String, dynamic>> _bgOptions = [
    {'label': 'Transparent', 'color': 0x00000000, 'display': Colors.transparent},
    {'label': 'Pure White', 'color': 0xFFFFFFFF, 'display': Colors.white},
    {'label': 'Passport Blue', 'color': 0xFF1D4ED8, 'display': const Color(0xFF1D4ED8)},
    {'label': 'Sky Blue', 'color': 0xFF0EA5E9, 'display': const Color(0xFF0EA5E9)},
    {'label': 'Deep Navy', 'color': 0xFF1E3A8A, 'display': const Color(0xFF1E3A8A)},
    {'label': 'Crimson Red', 'color': 0xFFDC2626, 'display': const Color(0xFFDC2626)},
    {'label': 'Rose Pink', 'color': 0xFFF43F5E, 'display': const Color(0xFFF43F5E)},
    {'label': 'Neon Pink', 'color': 0xFFEC4899, 'display': const Color(0xFFEC4899)},
    {'label': 'Soft Blush', 'color': 0xFFFBCFE8, 'display': const Color(0xFFFBCFE8)},
    {'label': 'Royal Purple', 'color': 0xFF7C3AED, 'display': const Color(0xFF7C3AED)},
    {'label': 'Lavender', 'color': 0xFFC4B5FD, 'display': const Color(0xFFC4B5FD)},
    {'label': 'Emerald', 'color': 0xFF10B981, 'display': const Color(0xFF10B981)},
    {'label': 'Mint Green', 'color': 0xFF6EE7B7, 'display': const Color(0xFF6EE7B7)},
    {'label': 'Teal Cyan', 'color': 0xFF14B8A6, 'display': const Color(0xFF14B8A6)},
    {'label': 'Sunshine Yellow', 'color': 0xFFFACC15, 'display': const Color(0xFFFACC15)},
    {'label': 'Sunset Orange', 'color': 0xFFF97316, 'display': const Color(0xFFF97316)},
    {'label': 'Studio Gold', 'color': 0xFFD97706, 'display': const Color(0xFFD97706)},
    {'label': 'Warm Cream', 'color': 0xFFFEF3C7, 'display': const Color(0xFFFEF3C7)},
    {'label': 'Silver Gray', 'color': 0xFF94A3B8, 'display': const Color(0xFF94A3B8)},
    {'label': 'Pitch Black', 'color': 0xFF0B0B0F, 'display': const Color(0xFF0B0B0F)},
  ];

  @override
  void initState() {
    super.initState();
    _processBgCutout();
  }

  Future<void> _processBgCutout() async {
    setState(() => _isProcessing = true);
    final isPro = context.read<AppStateProvider>().isProUser;

    final out = await ImageProcessorService.processImage(
      inputFile: widget.initialImage,
      toolType: AiToolType.bgRemove,
      intensity: _edgeSensitivity,
      isProUser: isPro,
      bgColorValue: _selectedBgColor,
    );

    if (!mounted) return;
    setState(() {
      _cutoutFile = out;
      _isProcessing = false;
    });
  }

  Future<void> _saveCutout() async {
    if (_cutoutFile == null) return;
    final appState = context.read<AppStateProvider>();

    final item = CreationItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      filePath: _cutoutFile!.path,
      toolName: 'AI BG Remover',
      createdAt: DateTime.now(),
      isProCreation: appState.isProUser,
    );

    await appState.recordCompletedEdit(item);
    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ResultPreviewScreen(
          originalFile: widget.initialImage,
          processedFile: _cutoutFile!,
          toolTitle: 'AI BG Remover',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeColorName = _bgOptions.firstWhere(
      (e) => e['color'] == _selectedBgColor,
      orElse: () => {'label': 'Transparent'},
    )['label'] as String;

    return Scaffold(
      appBar: AppBar(title: const Text('AI Background Remover')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      height: 320,
                      decoration: BoxDecoration(
                        color: AppTheme.bgCardElevated,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: AppTheme.borderSubtle, width: 1.5),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CustomPaint(painter: _CheckerboardPainter()),
                            if (_cutoutFile != null)
                              Image.file(_cutoutFile!, fit: BoxFit.contain)
                            else
                              Image.file(widget.initialImage, fit: BoxFit.contain),
                            if (_isProcessing)
                              Container(
                                color: Colors.black.withValues(alpha: 0.65),
                                child: const Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      CircularProgressIndicator(color: AppTheme.neonCyan),
                                      SizedBox(height: 12),
                                      Text(
                                        'Removing Background...',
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
                    const SizedBox(height: 18),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Replace Background Backdrop',
                          style: TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppTheme.bgCardElevated,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            activeColorName,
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
                      height: 54,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _bgOptions.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 11),
                        itemBuilder: (context, index) {
                          final opt = _bgOptions[index];
                          final colorVal = opt['color'] as int;
                          final isSelected = _selectedBgColor == colorVal;
                          return GestureDetector(
                            onTap: () {
                              setState(() => _selectedBgColor = colorVal);
                              _processBgCutout();
                            },
                            child: Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: opt['display'] as Color,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected ? AppTheme.neonPink : AppTheme.borderSubtle,
                                  width: isSelected ? 3.2 : 1.5,
                                ),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: AppTheme.neonPink.withValues(alpha: 0.45),
                                          blurRadius: 10,
                                        ),
                                      ]
                                    : [],
                              ),
                              child: colorVal == 0x00000000
                                  ? const Icon(Icons.grid_on_rounded, color: Colors.white70, size: 20)
                                  : isSelected
                                      ? Icon(
                                          Icons.check_rounded,
                                          color: colorVal == 0xFFFFFFFF ||
                                                  colorVal == 0xFFFACC15 ||
                                                  colorVal == 0xFFFEF3C7
                                              ? Colors.black
                                              : Colors.white,
                                          size: 20,
                                        )
                                      : null,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 18),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.bgCardDark,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppTheme.borderSubtle),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Cutout Edge Precision',
                                style: TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '${(_edgeSensitivity * 100).round()}%',
                                style: const TextStyle(
                                  color: AppTheme.neonCyan,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          Slider(
                            value: _edgeSensitivity,
                            min: 0.2,
                            max: 1.0,
                            activeColor: AppTheme.neonCyan,
                            inactiveColor: AppTheme.borderSubtle,
                            onChanged: (v) => setState(() => _edgeSensitivity = v),
                            onChangeEnd: (_) => _processBgCutout(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(18),
              child: GradientButton(
                label: _selectedBgColor == 0x00000000
                    ? 'Export Transparent PNG'
                    : 'Save Studio Backdrop HD',
                icon: Icons.download_rounded,
                colors: const [AppTheme.neonCyan, Color(0xFF3B82F6)],
                isLoading: _isProcessing,
                onPressed: _cutoutFile == null ? null : _saveCutout,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckerboardPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const double cell = 14.0;
    final paintLight = Paint()..color = const Color(0xFF252532);
    final paintDark = Paint()..color = const Color(0xFF1A1A24);

    for (double y = 0; y < size.height; y += cell) {
      for (double x = 0; x < size.width; x += cell) {
        final isEven = ((x / cell).floor() + (y / cell).floor()) % 2 == 0;
        canvas.drawRect(
          Rect.fromLTWH(x, y, cell, cell),
          isEven ? paintLight : paintDark,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
