import 'package:flutter/material.dart';

enum AiToolType {
  enhance,
  beautify,
  bgRemove,
  aiRetouch,
  improveClarity,
  aiRestore,
  colorize,
  descratch,
  aiEditor,
  aiArt,
  passportPhoto,
  socialResize,
  pencilSketch,
}

class AiToolModel {
  final AiToolType type;
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradientColors;
  final bool isProExclusive;
  final String badgeText;

  const AiToolModel({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradientColors,
    this.isProExclusive = false,
    this.badgeText = '',
  });

  static List<AiToolModel> get homeToolsGrid => const [
        AiToolModel(
          type: AiToolType.aiRetouch,
          title: 'AI Retouch',
          subtitle: 'Smooth skin & natural glow',
          icon: Icons.face_retouching_natural,
          gradientColors: [Color(0xFF8B5CF6), Color(0xFFEC4899)],
          badgeText: 'HOT',
        ),
        AiToolModel(
          type: AiToolType.improveClarity,
          title: 'Improve Clarity',
          subtitle: '4K crisp ultra sharpening',
          icon: Icons.hd_outlined,
          gradientColors: [Color(0xFF06B6D4), Color(0xFF3B82F6)],
          badgeText: 'HD',
        ),
        AiToolModel(
          type: AiToolType.passportPhoto,
          title: 'Passport Photo',
          subtitle: 'Auto blue/white ID cutout',
          icon: Icons.badge_rounded,
          gradientColors: [Color(0xFF2563EB), Color(0xFF06B6D4)],
          badgeText: 'PRO',
        ),
        AiToolModel(
          type: AiToolType.socialResize,
          title: 'Social Resize',
          subtitle: 'Insta 1:1, Story & YT HD',
          icon: Icons.aspect_ratio_rounded,
          gradientColors: [Color(0xFFEC4899), Color(0xFFF59E0B)],
          badgeText: 'NEW',
        ),
        AiToolModel(
          type: AiToolType.pencilSketch,
          title: 'Pencil Sketch',
          subtitle: 'Hand-drawn studio art',
          icon: Icons.draw_rounded,
          gradientColors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
        ),
        AiToolModel(
          type: AiToolType.aiRestore,
          title: 'AI Restore',
          subtitle: 'Revive old & faded photos',
          icon: Icons.history_edu_rounded,
          gradientColors: [Color(0xFFF59E0B), Color(0xFFEF4444)],
        ),
        AiToolModel(
          type: AiToolType.colorize,
          title: 'Colorize',
          subtitle: 'B&W to vibrant true colors',
          icon: Icons.palette_outlined,
          gradientColors: [Color(0xFF10B981), Color(0xFF06B6D4)],
        ),
        AiToolModel(
          type: AiToolType.descratch,
          title: 'Descratch',
          subtitle: 'Remove noise & dust marks',
          icon: Icons.auto_fix_high_rounded,
          gradientColors: [Color(0xFFEC4899), Color(0xFFF43F5E)],
        ),
        AiToolModel(
          type: AiToolType.aiEditor,
          title: 'AI Editor',
          subtitle: 'Pro lighting, contrast & tone',
          icon: Icons.tune_rounded,
          gradientColors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
        ),
        AiToolModel(
          type: AiToolType.aiArt,
          title: 'AI Art',
          subtitle: 'Cyberpunk, Anime & Oil styles',
          icon: Icons.brush_rounded,
          gradientColors: [Color(0xFFD946EF), Color(0xFF8B5CF6)],
          badgeText: 'NEW',
        ),
      ];
}
