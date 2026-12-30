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

  // Bottom Pro Studio Tabs: 0 = AI Mode, 1 = Adjust Color/Light, 2 = Crop & Rotate
  int _bottomStudioTab = 0;

  // Adjust Parameters
  String _activeAdjustKey = 'Exposure';
  double _exposure = 0.0;
  double _contrast = 0.0;
  double _saturation = 0.0;
  double _warmth = 0.0;
  double _sharpen = 0.0;

  // Crop & Rotate Parameters
  int _rotationAngle = 0;
  String _cropRatio = 'Original';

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
      exposure: _exposure,
      contrast: _contrast,
      saturation: _saturation,
      warmth: _warmth,
      sharpen: _sharpen,
      rotationAngle: _rotationAngle,
      cropRatio: _cropRatio,
    );

    if (!mounted) return;
    setState(() {
      _processedFile = output;
      _isProcessing = false;
    });
  }

  void _resetAllEdits() {
    setState(() {
      _intensity = 0.78;
      _exposure = 0.0;
      _contrast = 0.0;
      _saturation = 0.0;
      _warmth = 0.0;
      _sharpen = 0.0;
      _rotationAngle = 0;
      _cropRatio = 'Original';
    });
    _runAiProcessing();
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

  double _getCurrentAdjustValue() {
    switch (_activeAdjustKey) {
      case 'Exposure':
        return _exposure;
      case 'Contrast':
        return _contrast;
      case 'Saturation':
        return _saturation;
      case 'Warmth':
        return _warmth;
      case 'Sharpen':
        return _sharpen;
      default:
        return 0.0;
    }
  }

  void _updateCurrentAdjustValue(double val) {
    setState(() {
      switch (_activeAdjustKey) {
        case 'Exposure':
          _exposure = val;
          break;
        case 'Contrast':
          _contrast = val;
          break;
        case 'Saturation':
          _saturation = val;
          break;
        case 'Warmth':
          _warmth = val;
          break;
        case 'Sharpen':
          _sharpen = val;
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isPro = context.watch<AppStateProvider>().isProUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(_getToolLabel(_activeTool)),
        actions: [
          IconButton(
            tooltip: 'Reset Edits',
            icon: const Icon(Icons.refresh_rounded, color: AppTheme.textSecondary),
            onPressed: _resetAllEdits,
          ),
          GestureDetector(
            onTap: () => _selectResolution(_selectedResolution == '2K HD' ? '4K Ultra' : '2K HD'),
            child: Container(
              margin: const EdgeInsets.only(right: 14, top: 12, bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  _selectedResolution,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Main Photo Preview Area
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    InteractiveViewer(
                      minScale: 1.0,
                      maxScale: 4.0,
                      child: BeforeAfterSlider(
                        beforeFile: widget.initialImage,
                        afterFile: _processedFile ?? widget.initialImage,
                        height: 360,
                      ),
                    ),
                    if (_isProcessing)
                      Container(
                        height: 360,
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
                                'Applying Studio Changes...',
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

            // Dynamic Sub-Tool Controls Panel (Changes based on selected Studio Tab)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: const BoxDecoration(
                color: AppTheme.bgCardDark,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                border: Border(top: BorderSide(color: AppTheme.borderSubtle)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_bottomStudioTab == 0) _buildAiModeControls(isPro),
                  if (_bottomStudioTab == 1) _buildColorAdjustControls(),
                  if (_bottomStudioTab == 2) _buildCropRotateControls(),

                  const SizedBox(height: 10),

                  // Bottom Icon Switcher Pill (Matches Screenshot Tool Dock)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.bgCardElevated,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: AppTheme.borderSubtle),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildDockTab(
                          index: 0,
                          icon: Icons.auto_awesome,
                          label: 'AI Magic',
                        ),
                        _buildDockTab(
                          index: 1,
                          icon: Icons.wb_sunny_outlined,
                          label: 'Adjust',
                        ),
                        _buildDockTab(
                          index: 2,
                          icon: Icons.crop_rotate_rounded,
                          label: 'Crop & Rotate',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  GradientButton(
                    label: 'Save HD Photo ($_selectedResolution)',
                    icon: Icons.check_circle_outline_rounded,
                    height: 50,
                    isLoading: _isProcessing,
                    onPressed: _processedFile == null ? null : _finishAndSave,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDockTab({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final active = _bottomStudioTab == index;
    return GestureDetector(
      onTap: () => setState(() => _bottomStudioTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          gradient: active ? AppTheme.primaryGradient : null,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            Icon(icon, color: active ? Colors.white : AppTheme.textSecondary, size: 18),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: active ? Colors.white : AppTheme.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAiModeControls(bool isPro) {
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

    return Column(
      children: [
        Row(
          children: [
            _buildResButton('2K HD', false, isPro),
            const SizedBox(width: 8),
            _buildResButton('4K Ultra', true, isPro),
            const SizedBox(width: 8),
            _buildResButton('8K Pro', true, isPro),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Text('Strength', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
            Expanded(
              child: Slider(
                value: _intensity,
                min: 0.2,
                max: 1.0,
                activeColor: AppTheme.neonPink,
                onChanged: (v) => setState(() => _intensity = v),
                onChangeEnd: (_) => _runAiProcessing(),
              ),
            ),
            Text(
              '${(_intensity * 100).round()}%',
              style: const TextStyle(color: AppTheme.neonPink, fontWeight: FontWeight.w800, fontSize: 12),
            ),
          ],
        ),
        SizedBox(
          height: 36,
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
                backgroundColor: AppTheme.bgCardElevated,
                labelStyle: TextStyle(
                  color: selected ? Colors.white : AppTheme.textSecondary,
                  fontWeight: FontWeight.w700,
                  fontSize: 11.5,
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
    );
  }

  Widget _buildColorAdjustControls() {
    final adjustItems = [
      {'key': 'Exposure', 'icon': Icons.wb_sunny_outlined},
      {'key': 'Contrast', 'icon': Icons.contrast_rounded},
      {'key': 'Saturation', 'icon': Icons.invert_colors_on_outlined},
      {'key': 'Warmth', 'icon': Icons.thermostat_outlined},
      {'key': 'Sharpen', 'icon': Icons.details_rounded},
    ];

    final currentVal = _getCurrentAdjustValue();
    final isSharpen = _activeAdjustKey == 'Sharpen';

    return Column(
      children: [
        Row(
          children: [
            Text(
              _activeAdjustKey,
              style: const TextStyle(color: AppTheme.textPrimary, fontSize: 12.5, fontWeight: FontWeight.w700),
            ),
            Expanded(
              child: Slider(
                value: currentVal,
                min: isSharpen ? 0.0 : -1.0,
                max: 1.0,
                activeColor: AppTheme.neonCyan,
                onChanged: _updateCurrentAdjustValue,
                onChangeEnd: (_) => _runAiProcessing(),
              ),
            ),
            Text(
              '${(currentVal * 100).round()}',
              style: const TextStyle(color: AppTheme.neonCyan, fontWeight: FontWeight.w800, fontSize: 12),
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: adjustItems.map((item) {
            final key = item['key'] as String;
            final selected = key == _activeAdjustKey;
            return GestureDetector(
              onTap: () => setState(() => _activeAdjustKey = key),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: selected ? AppTheme.neonCyan.withValues(alpha: 0.25) : AppTheme.bgCardElevated,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected ? AppTheme.neonCyan : AppTheme.borderSubtle,
                      ),
                    ),
                    child: Icon(
                      item['icon'] as IconData,
                      color: selected ? AppTheme.neonCyan : AppTheme.textPrimary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    key,
                    style: TextStyle(
                      color: selected ? AppTheme.neonCyan : AppTheme.textSecondary,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildCropRotateControls() {
    final ratios = ['Original', '1:1', '4:5', '16:9', '9:16'];
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Aspect Ratio Crop',
              style: TextStyle(color: AppTheme.textPrimary, fontSize: 13, fontWeight: FontWeight.w700),
            ),
            TextButton.icon(
              onPressed: () {
                setState(() => _rotationAngle = (_rotationAngle + 90) % 360);
                _runAiProcessing();
              },
              icon: const Icon(Icons.rotate_right_rounded, color: AppTheme.neonPink, size: 18),
              label: Text(
                'Rotate 90° (${_rotationAngle}°)',
                style: const TextStyle(color: AppTheme.neonPink, fontWeight: FontWeight.w700, fontSize: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: ratios.map((r) {
            final selected = r == _cropRatio;
            return Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() => _cropRatio = r);
                  _runAiProcessing();
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    gradient: selected ? AppTheme.primaryGradient : null,
                    color: selected ? null : AppTheme.bgCardElevated,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: selected ? Colors.white38 : AppTheme.borderSubtle,
                    ),
                  ),
                  child: Text(
                    r,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: selected ? Colors.white : AppTheme.textSecondary,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildResButton(String label, bool requiresPro, bool isProUser) {
    final isSelected = _selectedResolution == label;
    return Expanded(
      child: GestureDetector(
        onTap: () => _selectResolution(label),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            gradient: isSelected ? AppTheme.primaryGradient : null,
            color: isSelected ? null : AppTheme.bgCardElevated,
            borderRadius: BorderRadius.circular(10),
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
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (requiresPro && !isProUser) ...[
                const SizedBox(width: 4),
                const Icon(Icons.diamond_rounded, color: AppTheme.goldAccent, size: 12),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
