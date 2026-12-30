import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../models/ai_tool_model.dart';
import '../providers/app_state_provider.dart';
import '../screens_auth/paywall_screen.dart';
import '../screens_tools/bg_remover_screen.dart';
import '../screens_tools/photo_editor_screen.dart';

class AiPortraitsScreen extends StatelessWidget {
  const AiPortraitsScreen({super.key});

  Future<void> _openPortraitTool(BuildContext context, AiToolType tool) async {
    final appState = context.read<AppStateProvider>();
    if (!appState.canPerformEdit) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PaywallScreen(isFromLogin: false)),
      );
      return;
    }

    final picker = ImagePicker();
    final XFile? picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null || !context.mounted) return;

    final file = File(picked.path);
    if (tool == AiToolType.bgRemove) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => BgRemoverScreen(initialImage: file)),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PhotoEditorScreen(
            initialImage: file,
            selectedTool: tool,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final styles = [
      {
        'name': 'ID & Passport Cutout',
        'tag': 'BG REMOVE',
        'tool': AiToolType.bgRemove,
        'colors': [const Color(0xFF06B6D4), const Color(0xFF3B82F6)],
        'icon': Icons.badge_rounded,
      },
      {
        'name': 'Glamour Face Retouch',
        'tag': 'BEAUTY AI',
        'tool': AiToolType.aiRetouch,
        'colors': [const Color(0xFFEC4899), const Color(0xFF8B5CF6)],
        'icon': Icons.face_retouching_natural,
      },
      {
        'name': 'Old Family Photo Fix',
        'tag': 'RESTORE',
        'tool': AiToolType.aiRestore,
        'colors': [const Color(0xFFF59E0B), const Color(0xFFEF4444)],
        'icon': Icons.history_edu_rounded,
      },
      {
        'name': 'Anime & Digital Art',
        'tag': 'AI ART',
        'tool': AiToolType.aiArt,
        'colors': [const Color(0xFFD946EF), const Color(0xFF6366F1)],
        'icon': Icons.brush_rounded,
      },
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('AI Portrait Studio')),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: GridView.builder(
          itemCount: styles.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 0.92,
          ),
          itemBuilder: (context, index) {
            final item = styles[index];
            final colors = item['colors'] as List<Color>;
            return GestureDetector(
              onTap: () => _openPortraitTool(context, item['tool'] as AiToolType),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: colors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: colors.first.withValues(alpha: 0.3),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        item['tag'] as String,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Center(
                      child: Icon(
                        item['icon'] as IconData,
                        color: Colors.white,
                        size: 56,
                      ),
                    ),
                    Text(
                      item['name'] as String,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
