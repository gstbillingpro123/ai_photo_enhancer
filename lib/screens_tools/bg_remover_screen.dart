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
  double _edgeSensitivity = 0.65;
  int _selectedBgColor = 0x00000000;
  File? _cutoutFile;
  bool _isProcessing = false;

  final List<Map<String, dynamic>> _bgOptions = [
    {'label': 'Transparent', 'color': 0x00000000, 'display': Colors.transparent},
    {'label': 'Pure White', 'color': 0xFFFFFFFF, 'display': Colors.white},
    {'label': 'Studio Blue', 'color': 0xFF2563EB, 'display': const Color(0xFF2563EB)},
    {'label': 'Neon Pink', 'color': 0xFFEC4899, 'display': const Color(0xFFEC4899)},
    {'label': 'Royal Purple', 'color': 0xFF7C3AED, 'display': const Color(0xFF7C3AED)},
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

                    const Text(
                      'Replace Background Backdrop',
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 52,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _bgOptions.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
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
                                  width: isSelected ? 3 : 1.5,
                                ),
                              ),
                              child: colorVal == 0x00000000
                                  ? const Icon(Icons.grid_on_rounded, color: Colors.white70, size: 20)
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
                label: 'Export Transparent PNG',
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
