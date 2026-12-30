import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../models/ai_tool_model.dart';
import '../models/creation_item.dart';
import '../providers/app_state_provider.dart';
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
  double _intensity = 0.75;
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

    final output = await ImageProcessorService.processImage(
      inputFile: widget.initialImage,
      toolType: _activeTool,
      intensity: _intensity,
      isProUser: isPro,
    );

    if (!mounted) return;
    setState(() {
      _processedFile = output;
      _isProcessing = false;
    });
  }

  Future<void> _finishAndSave() async {
    if (_processedFile == null) return;
    final appState = context.read<AppStateProvider>();

    final item = CreationItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      filePath: _processedFile!.path,
      toolName: _getToolLabel(_activeTool),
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
          toolTitle: _getToolLabel(_activeTool),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final quickTools = [
      AiToolType.enhance,
      AiToolType.beautify,
      AiToolType.passportPhoto,
      AiToolType.socialResize,
      AiToolType.pencilSketch,
      AiToolType.improveClarity,
      AiToolType.aiRetouch,
      AiToolType.aiRestore,
      AiToolType.colorize,
      AiToolType.descratch,
      AiToolType.aiEditor,
      AiToolType.aiArt,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_getToolLabel(_activeTool)),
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
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        BeforeAfterSlider(
                          beforeFile: widget.initialImage,
                          afterFile: _processedFile ?? widget.initialImage,
                          height: 330,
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
                                    'AI Studio Engine Processing...',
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
                    const SizedBox(height: 20),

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
                      'Switch AI Mode',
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
                label: 'Apply & Continue to HD Save',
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
}
