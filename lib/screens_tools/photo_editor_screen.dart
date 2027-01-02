import 'dart:io';
import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../config/app_theme.dart';
import '../models/ai_tool_model.dart';
import '../providers/app_state_provider.dart';
import '../screens_auth/paywall_screen.dart';
import '../services/image_processor_service.dart';
import '../widgets/before_after_slider.dart';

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
  File? _processedFile;
  bool _isProcessing = true;
  bool _isSaving = false;
  double _strength = 0.78;
  String _quality = '2K HD';

  @override
  void initState() {
    super.initState();
    _activeTool = widget.selectedTool;
    _runEdit();
  }

  Future<void> _runEdit() async {
    setState(() => _isProcessing = true);
    final isPro = context.read<AppStateProvider>().isProUser;
    try {
      final out = await ImageProcessorService.processImage(
        inputFile: widget.initialImage,
        toolType: _activeTool,
        intensity: _strength,
        isProUser: isPro,
      );
      if (!mounted) return;
      setState(() {
        _processedFile = out;
        _isProcessing = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: AppTheme.errorRed),
      );
    }
  }

  Future<void> _savePhoto() async {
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
          content: Text(
            'Your photo has been saved to your Phone Gallery in $_quality.',
            style: const TextStyle(color: AppTheme.textSecondary),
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
      await Share.shareXFiles([XFile(target.path)], text: 'Save Enhanced Photo');
    }
  }

  String _toolLabel(AiToolType t) {
    switch (t) {
      case AiToolType.enhance:
        return 'Enhance HD';
      case AiToolType.beautify:
        return 'Beautify Glow';
      case AiToolType.aiRetouch:
        return 'AI Retouch';
      case AiToolType.improveClarity:
        return 'Improve Clarity';
      case AiToolType.passportPhoto:
        return 'Passport Photo';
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
      default:
        return 'AI Studio';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPro = context.watch<AppStateProvider>().isProUser;
    final quickTools = [
      AiToolType.enhance,
      AiToolType.beautify,
      AiToolType.aiRetouch,
      AiToolType.improveClarity,
      AiToolType.aiArt,
      AiToolType.colorize,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_toolLabel(_activeTool)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _isProcessing ? null : _runEdit,
          ),
          Container(
            margin: const EdgeInsets.only(right: 14, top: 12, bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: AppTheme.neonPink.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.neonPink),
            ),
            child: Center(
              child: Text(
                _quality,
                style: const TextStyle(
                  color: AppTheme.neonPink,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    BeforeAfterSlider(
                      height: double.infinity,
                      beforeFile: widget.initialImage,
                      afterFile: _processedFile ?? widget.initialImage,
                    ),
                    if (_isProcessing)
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(color: AppTheme.neonPink),
                              SizedBox(height: 12),
                              Text(
                                'AI Studio Processing...',
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              Row(
                children: ['2K HD', '4K Ultra', '8K Pro'].map((q) {
                  final selected = _quality == q;
                  final locked = q != '2K HD' && !isPro;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () {
                        if (locked) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const PaywallScreen(isFromLogin: false)),
                          );
                          return;
                        }
                        setState(() => _quality = q);
                      },
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          gradient: selected ? AppTheme.primaryGradient : null,
                          color: selected ? null : AppTheme.bgCardDark,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: selected ? Colors.transparent : AppTheme.borderSubtle),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              q,
                              style: TextStyle(
                                color: selected ? Colors.white : AppTheme.textSecondary,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (locked) ...[
                              const SizedBox(width: 4),
                              const Icon(Icons.diamond_rounded, color: AppTheme.goldAccent, size: 13),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  const Text('Strength', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                  Expanded(
                    child: Slider(
                      value: _strength,
                      min: 0.1,
                      max: 1.0,
                      activeColor: AppTheme.neonPink,
                      onChanged: (v) => setState(() => _strength = v),
                      onChangeEnd: (_) => _runEdit(),
                    ),
                  ),
                  Text(
                    '${(_strength * 100).round()}%',
                    style: const TextStyle(color: AppTheme.neonPink, fontWeight: FontWeight.w800),
                  ),
                ],
              ),

              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: quickTools.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, idx) {
                    final t = quickTools[idx];
                    final sel = t == _activeTool;
                    return GestureDetector(
                      onTap: () {
                        setState(() => _activeTool = t);
                        _runEdit();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: sel ? AppTheme.neonPurple.withValues(alpha: 0.25) : AppTheme.bgCardDark,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: sel ? AppTheme.neonPurple : AppTheme.borderSubtle),
                        ),
                        child: Center(
                          child: Text(
                            _toolLabel(t),
                            style: TextStyle(
                              color: sel ? Colors.white : AppTheme.textSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: (_isProcessing || _isSaving) ? null : _savePhoto,
                  icon: const Icon(Icons.check_circle_outline_rounded, color: Colors.white),
                  label: Ink(
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: Text(
                        _isSaving ? 'Saving to Gallery...' : 'Save HD Photo ($_quality)',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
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
