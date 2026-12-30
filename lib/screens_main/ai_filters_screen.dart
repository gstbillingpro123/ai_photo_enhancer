import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../models/ai_tool_model.dart';
import '../providers/app_state_provider.dart';
import '../screens_auth/paywall_screen.dart';
import '../screens_tools/photo_editor_screen.dart';

class AiFiltersScreen extends StatelessWidget {
  const AiFiltersScreen({super.key});

  Future<void> _selectFilter(BuildContext context, AiToolType tool) async {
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

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PhotoEditorScreen(
          initialImage: File(picked.path),
          selectedTool: tool,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filters = [
      {
        'title': 'Neon Cyberpunk AI',
        'desc': 'Vibrant magenta & violet futuristic glow',
        'tool': AiToolType.aiArt,
        'colors': [const Color(0xFF8B5CF6), const Color(0xFFEC4899)],
        'icon': Icons.bolt_rounded,
      },
      {
        'title': 'True Colorize Vintage',
        'desc': 'Turn black & white memories into vivid color',
        'tool': AiToolType.colorize,
        'colors': [const Color(0xFF10B981), const Color(0xFF06B6D4)],
        'icon': Icons.color_lens_rounded,
      },
      {
        'title': 'Cinematic Studio HDR',
        'desc': 'Deep contrast & rich magazine tone',
        'tool': AiToolType.aiEditor,
        'colors': [const Color(0xFFF59E0B), const Color(0xFFEF4444)],
        'icon': Icons.movie_filter_rounded,
      },
      {
        'title': 'Crystal 4K Clarity',
        'desc': 'Ultra-sharp details & texture boost',
        'tool': AiToolType.improveClarity,
        'colors': [const Color(0xFF06B6D4), const Color(0xFF3B82F6)],
        'icon': Icons.hd_rounded,
      },
      {
        'title': 'Soft Porcelain Glow',
        'desc': 'Natural beauty retouch & warm skin tone',
        'tool': AiToolType.beautify,
        'colors': [const Color(0xFFEC4899), const Color(0xFFF43F5E)],
        'icon': Icons.auto_awesome,
      },
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('AI Creative Filters')),
      body: ListView.separated(
        padding: const EdgeInsets.all(18),
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemBuilder: (context, index) {
          final item = filters[index];
          final colors = item['colors'] as List<Color>;
          return GestureDetector(
            onTap: () => _selectFilter(context, item['tool'] as AiToolType),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    colors.first.withValues(alpha: 0.25),
                    colors.last.withValues(alpha: 0.12),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: colors.first.withValues(alpha: 0.45)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: colors),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(item['icon'] as IconData, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['title'] as String,
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item['desc'] as String,
                          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: AppTheme.textPrimary),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
