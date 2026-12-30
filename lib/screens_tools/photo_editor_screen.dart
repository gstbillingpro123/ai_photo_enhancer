import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../models/ai_tool_model.dart';
import '../models/creation_item.dart';
import '../providers/app_state_provider.dart';
import '../screens_auth/paywall_screen.dart';
import '../services/image_processor_service.dart';
import '../widgets/before_after_slider.dart';
import '../widgets/gradient_button.dart';
import 'result_preview_screen.dart';

class PhotoEditorScreen extends StatefulWidget {
  final File initialImage;
  final AiToolType selectedTool;

  const PhotoEditorScreen({
    super.key,
    required this.initialImage,
    required this.selectedTool,
  });

  @override
  State<PhotoEditorScreen> createState() => _PhotoEditorScreenState();
}

class _PhotoEditorScreenState extends State<PhotoEditorScreen> {
  late AiToolType _activeTool;
  double _intensity = 0.78;
  String _selectedResolution = '2K HD';
  File? _processedFile;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _activeTool = widget.selectedTool;
    _runAiProcessing();
  }

  String _getToolLabel(AiToolType type) {
    switch (type) {
      case AiToolType.enhance:
        return 'Enhance HD';
      case AiToolType.beautify:
        return 'Beautify Glow';
      case AiToolType.bgRemove:
        return 'BG Remove';
      case AiToolType.aiRetouch:
        return 'AI Retouch';
      case AiToolType.improveClarity:
        return 'Improve Clarity';
      case AiToolType.passportPhoto:
        return 'Passport Photo';
      case AiToolType.socialResize:
        return 'Social Resize';
      case AiToolType.pencilSketch:
        return 'Pencil Sketch';
      case AiToolType.aiRestore:
        return 'AI Restore';
      case AiToolType.colorize:
        return 'Colorize';
      case AiToolType.descratch:
        return 'Descratch';
      case AiToolType.aiEditor:
        return 'AI Editor';
      case AiToolType.aiArt:
        return 'AI Art';
    }
  }

  Future<void> _runAiProcessing() async {
    setState(() => _isProcessing = true);
    final isPro = context.read<AppStateProvider>().isProUser;

    // Boost intensity slightly for 4K / 8K Pro modes
    double effectiveIntensity = _intensity;
    if (_selectedResolution == '4K Ultra') {
      effectiveIntensity = (_intensity * 1.08).clamp(0.2, 1.0);
    } else if (_selectedResolution == '8K Pro') {
      effectiveIntensity = (_intensity * 1.15).clamp(0.2, 1.0);
    }

    final output = await ImageProcessorService.processImage(
      inputFile: widget.initialImage,
      toolType: _activeTool,
      intensity: effectiveIntensity,
      isProUser: isPro,
    );

    if (!mounted) return;
    setState(() {
      _processedFile = output;
      _isProcessing = false;
    });
  }

  void _selectResolution(String res) {
    final isPro = context.read<AppStateProvider>().isProUser;
    if ((res == '4K Ultra' || res == '8K Pro') && !isPro) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PaywallScreen(isFromLogin: false)),
      );
      return;
    }
    setState(() => _selectedResolution = res);
    _runAiProcessing();
  }

  Future<void> _finishAndSave() async {
    if (_processedFile == null) return;
    final appState = context.read<AppStateProvider>();

    final item = CreationItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      filePath: _processedFile!.path,
      toolName: '${_getToolLabel(_activeTool)} ($_selectedResolution)',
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
          processedFile: _processedFile!,
          toolTitle: '${_getToolLabel(_activeTool)} • $_selectedResolution',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isPro = context.watch<AppStateProvider>().isProUser;

    final quickTools = [
      AiToolType.enhance,
      AiToolType.beautify,
      AiToolType.aiRetouch,
      AiToolType.improveClarity,
      AiToolType.passportPhoto,
      AiToolType.socialResize,
      AiToolType.pencilSketch,
      AiToolType.aiRestore,
      AiToolType.colorize,
      AiToolType.descratch,
      AiToolType.aiEditor,
      AiToolType.aiArt,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_getToolLabel(_activeTool)),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 14),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                _selectedResolution,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Interactive Pinch-to-Zoom + Before/After Split Slider
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        InteractiveViewer(
                          minScale: 1.0,
                          maxScale: 4.0,
                          child: BeforeAfterSlider(
                            beforeFile: widget.initialImage,
                            afterFile: _processedFile ?? widget.initialImage,
                            height: 330,
                          ),
                        ),
                        if (_isProcessing)
                          Container(
                            height: 330,
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.65),
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: const Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircularProgressIndicator(color: AppTheme.neonPink),
                                  SizedBox(height: 12),
                                  Text(
                                    'AI Studio Engine Enhancing...',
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
                    const SizedBox(height: 6),
                    const Center(
                      child: Text(
                        'Pinch with 2 fingers to zoom details • Slide bar to compare',
                        style: TextStyle(color: AppTheme.textMuted, fontSize: 11),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Upfoto-Style Resolution Selector (2K Free vs 4K/8K Pro)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.bgCardDark,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppTheme.borderSubtle),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Output Resolution Quality',
                            style: TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              _buildResButton('2K HD', false, isPro),
                              const SizedBox(width: 8),
                              _buildResButton('4K Ultra', true, isPro),
                              const SizedBox(width: 8),
                              _buildResButton('8K Pro', true, isPro),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // AI Strength Slider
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
                                'AI Strength Intensity',
                                style: TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '${(_intensity * 100).round()}%',
                                style: const TextStyle(
                                  color: AppTheme.neonPink,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          Slider(
                            value: _intensity,
                            min: 0.2,
                            max: 1.0,
                            activeColor: AppTheme.neonPink,
                            inactiveColor: AppTheme.borderSubtle,
                            onChanged: (val) => setState(() => _intensity = val),
                            onChangeEnd: (_) => _runAiProcessing(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    const Text(
                      'One-Tap AI Style & Mode',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 42,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: quickTools.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final t = quickTools[index];
                          final selected = t == _activeTool;
                          return ChoiceChip(
                            label: Text(_getToolLabel(t)),
                            selected: selected,
                            selectedColor: AppTheme.neonPurple,
                            backgroundColor: AppTheme.bgCardDark,
                            labelStyle: TextStyle(
                              color: selected ? Colors.white : AppTheme.textSecondary,
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                            onSelected: (_) {
                              setState(() => _activeTool = t);
                              _runAiProcessing();
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(18),
              child: GradientButton(
                label: 'Apply & Save $_selectedResolution',
                icon: Icons.check_circle_outline_rounded,
                isLoading: _isProcessing,
                onPressed: _processedFile == null ? null : _finishAndSave,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResButton(String label, bool requiresPro, bool isProUser) {
    final isSelected = _selectedResolution == label;
    return Expanded(
      child: GestureDetector(
        onTap: () => _selectResolution(label),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            gradient: isSelected ? AppTheme.primaryGradient : null,
            color: isSelected ? null : AppTheme.bgCardElevated,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? Colors.white38 : AppTheme.borderSubtle,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppTheme.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (requiresPro && !isProUser) ...[
                const SizedBox(width: 4),
                const Icon(Icons.diamond_rounded, color: AppTheme.goldAccent, size: 13),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
