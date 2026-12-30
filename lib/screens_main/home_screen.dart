import 'dart:io';
import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../config/app_constants.dart';
import '../config/app_theme.dart';
import '../models/ai_tool_model.dart';
import '../providers/app_state_provider.dart';
import '../screens_auth/paywall_screen.dart';
import '../screens_tools/bg_remover_screen.dart';
import '../screens_tools/photo_editor_screen.dart';
import '../widgets/before_after_slider.dart';
import '../widgets/gradient_button.dart';
import '../widgets/offer_timer_pill.dart';

class _StylePreset {
  final String title;
  final String badge;
  final AiToolType? tool;
  final String? videoMotionType;
  final List<Color> gradient;
  final IconData icon;
  final bool isPolaroidFrame;

  const _StylePreset({
    required this.title,
    required this.badge,
    this.tool,
    this.videoMotionType,
    required this.gradient,
    required this.icon,
    this.isPolaroidFrame = false,
  });
}

class _CategoryGroup {
  final String heading;
  final List<_StylePreset> items;

  const _CategoryGroup({
    required this.heading,
    required this.items,
  });
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ImagePicker _picker = ImagePicker();
  final ScrollController _scrollController = ScrollController();
  bool _showScrollTop = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.offset > 350 && !_showScrollTop) {
        setState(() => _showScrollTop = true);
      } else if (_scrollController.offset <= 350 && _showScrollTop) {
        setState(() => _showScrollTop = false);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  List<_CategoryGroup> get _allCategories => const [
        _CategoryGroup(
          heading: 'Magic Videos 🎬',
          items: [
            _StylePreset(
              title: '3D Zoom Star',
              badge: 'HOT',
              videoMotionType: '3D Cinematic Zoom',
              gradient: [Color(0xFF8B5CF6), Color(0xFFEC4899)],
              icon: Icons.movie_creation_rounded,
            ),
            _StylePreset(
              title: 'Neon Storm',
              badge: 'AI',
              videoMotionType: 'Neon Glow Motion',
              gradient: [Color(0xFF06B6D4), Color(0xFF3B82F6)],
              icon: Icons.auto_awesome_motion,
            ),
            _StylePreset(
              title: 'Royal Swing',
              badge: 'NEW',
              videoMotionType: 'Royal Parallax Wave',
              gradient: [Color(0xFFF59E0B), Color(0xFFEF4444)],
              icon: Icons.slow_motion_video_rounded,
            ),
            _StylePreset(
              title: 'Portrait Live',
              badge: 'HD',
              videoMotionType: 'Smooth Studio Pan',
              gradient: [Color(0xFF10B981), Color(0xFF059669)],
              icon: Icons.video_camera_front_rounded,
            ),
          ],
        ),
        _CategoryGroup(
          heading: 'Popular 🔥',
          items: [
            _StylePreset(
              title: 'Passport ID Pro',
              badge: 'HOT',
              tool: AiToolType.passportPhoto,
              gradient: [Color(0xFF2563EB), Color(0xFF06B6D4)],
              icon: Icons.badge_rounded,
            ),
            _StylePreset(
              title: '3D Cartoon AI',
              badge: 'PRO',
              tool: AiToolType.aiArt,
              gradient: [Color(0xFFEC4899), Color(0xFF8B5CF6)],
              icon: Icons.face_retouching_natural,
            ),
            _StylePreset(
              title: 'Pencil Sketch',
              badge: 'NEW',
              tool: AiToolType.pencilSketch,
              gradient: [Color(0xFF475569), Color(0xFF1E293B)],
              icon: Icons.draw_rounded,
            ),
            _StylePreset(
              title: 'Insta 1:1 Fit',
              badge: 'HD',
              tool: AiToolType.socialResize,
              gradient: [Color(0xFFF59E0B), Color(0xFFEF4444)],
              icon: Icons.aspect_ratio_rounded,
            ),
          ],
        ),
        _CategoryGroup(
          heading: 'AI Aesthetics 🌈',
          items: [
            _StylePreset(
              title: '90s Anime',
              badge: 'RETRO',
              tool: AiToolType.aiArt,
              gradient: [Color(0xFFF43F5E), Color(0xFFFB923C)],
              icon: Icons.auto_awesome,
            ),
            _StylePreset(
              title: 'Clay 3D Art',
              badge: 'HOT',
              tool: AiToolType.beautify,
              gradient: [Color(0xFFD97706), Color(0xFF78350F)],
              icon: Icons.emoji_emotions_rounded,
            ),
            _StylePreset(
              title: 'Glam Doll',
              badge: 'PINK',
              tool: AiToolType.aiRetouch,
              gradient: [Color(0xFFEC4899), Color(0xFFF472B6)],
              icon: Icons.favorite_rounded,
            ),
          ],
        ),
        _CategoryGroup(
          heading: 'Artistic 🎨',
          items: [
            _StylePreset(
              title: 'Kimono Art',
              badge: 'ART',
              tool: AiToolType.aiArt,
              gradient: [Color(0xFFB45309), Color(0xFF7C2D12)],
              icon: Icons.palette_rounded,
            ),
            _StylePreset(
              title: 'Beach Glow',
              badge: 'SUN',
              tool: AiToolType.colorize,
              gradient: [Color(0xFF0284C7), Color(0xFFF59E0B)],
              icon: Icons.wb_sunny_rounded,
            ),
            _StylePreset(
              title: 'Spectre Ink',
              badge: 'DARK',
              tool: AiToolType.pencilSketch,
              gradient: [Color(0xFF312E81), Color(0xFF1E1B4B)],
              icon: Icons.brush_rounded,
            ),
          ],
        ),
        _CategoryGroup(
          heading: 'Winter Vibe & New Year 🎉',
          items: [
            _StylePreset(
              title: 'Winter Snow',
              badge: '❄️',
              tool: AiToolType.improveClarity,
              gradient: [Color(0xFF1E3A8A), Color(0xFF38BDF8)],
              icon: Icons.ac_unit_rounded,
            ),
            _StylePreset(
              title: 'New Year Gold',
              badge: '2027',
              tool: AiToolType.aiEditor,
              gradient: [Color(0xFFD97706), Color(0xFF111827)],
              icon: Icons.celebration_rounded,
            ),
            _StylePreset(
              title: 'Adventure Hero',
              badge: 'EPIC',
              tool: AiToolType.enhance,
              gradient: [Color(0xFF7C3AED), Color(0xFF3B82F6)],
              icon: Icons.explore_rounded,
            ),
          ],
        ),
        _CategoryGroup(
          heading: 'Polaroid Style 📸',
          items: [
            _StylePreset(
              title: 'Memory Frame',
              badge: 'SNAP',
              tool: AiToolType.aiRestore,
              gradient: [Color(0xFF991B1B), Color(0xFFB45309)],
              icon: Icons.camera_alt_rounded,
              isPolaroidFrame: true,
            ),
            _StylePreset(
              title: 'Couple Story',
              badge: 'LOVE',
              tool: AiToolType.beautify,
              gradient: [Color(0xFF831843), Color(0xFF4C1D95)],
              icon: Icons.favorite_border_rounded,
              isPolaroidFrame: true,
            ),
            _StylePreset(
              title: 'Birthday Wish',
              badge: '🎂',
              tool: AiToolType.colorize,
              gradient: [Color(0xFF047857), Color(0xFF065F46)],
              icon: Icons.cake_rounded,
              isPolaroidFrame: true,
            ),
          ],
        ),
        _CategoryGroup(
          heading: 'Fantasy & Anime World 🦄',
          items: [
            _StylePreset(
              title: 'Butterfly Fairy',
              badge: 'MAGIC',
              tool: AiToolType.aiArt,
              gradient: [Color(0xFF10B981), Color(0xFFF59E0B)],
              icon: Icons.flutter_dash_rounded,
            ),
            _StylePreset(
              title: 'Mini Me 3D',
              badge: 'CUTE',
              tool: AiToolType.aiArt,
              gradient: [Color(0xFF6366F1), Color(0xFFEC4899)],
              icon: Icons.child_care_rounded,
            ),
            _StylePreset(
              title: 'Royal Wedding',
              badge: 'VIP',
              tool: AiToolType.aiRetouch,
              gradient: [Color(0xFFBE185D), Color(0xFFF43F5E)],
              icon: Icons.diamond_rounded,
            ),
          ],
        ),
        _CategoryGroup(
          heading: "Autumn, B&W & '90s Yearbook 🎓",
          items: [
            _StylePreset(
              title: 'Golden Field',
              badge: 'AUTUMN',
              tool: AiToolType.colorize,
              gradient: [Color(0xFFB45309), Color(0xFF92400E)],
              icon: Icons.park_rounded,
            ),
            _StylePreset(
              title: 'Black & White',
              badge: 'MONO',
              tool: AiToolType.aiEditor,
              gradient: [Color(0xFF334155), Color(0xFF09090B)],
              icon: Icons.contrast_rounded,
            ),
            _StylePreset(
              title: "'90s Yearbook",
              badge: '90s',
              tool: AiToolType.aiRestore,
              gradient: [Color(0xFF1D4ED8), Color(0xFF9333EA)],
              icon: Icons.school_rounded,
            ),
            _StylePreset(
              title: 'Fashion Elite',
              badge: 'PRO',
              tool: AiToolType.improveClarity,
              gradient: [Color(0xFF18181B), Color(0xFF3F3F46)],
              icon: Icons.checkroom_rounded,
            ),
          ],
        ),
      ];

  Future<void> _pickAndLaunchTool(
    AiToolType toolType, {
    ImageSource source = ImageSource.gallery,
  }) async {
    final appState = context.read<AppStateProvider>();
    if (!appState.canPerformEdit) {
      _showLimitReachedDialog();
      return;
    }

    final XFile? picked = await _picker.pickImage(
      source: source,
      imageQuality: 95,
    );
    if (picked == null || !mounted) return;

    final file = File(picked.path);
    if (toolType == AiToolType.bgRemove) {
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
            selectedTool: toolType,
          ),
        ),
      );
    }
  }

  Future<void> _launchMagicVideoStudio(String motionStyle) async {
    final appState = context.read<AppStateProvider>();
    if (!appState.canPerformEdit) {
      _showLimitReachedDialog();
      return;
    }

    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 95,
    );
    if (picked == null || !mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _MagicVideoPlayerScreen(
          imageFile: File(picked.path),
          motionStyle: motionStyle,
        ),
      ),
    );
  }

  void _showSourceSelector(AiToolType toolType) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.bgCardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.borderSubtle,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Select Photo Source',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _buildSourceTile(
                    icon: Icons.photo_library_rounded,
                    label: 'Phone Gallery',
                    colors: const [AppTheme.neonPurple, AppTheme.neonPink],
                    onTap: () {
                      Navigator.pop(ctx);
                      _pickAndLaunchTool(toolType, source: ImageSource.gallery);
                    },
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _buildSourceTile(
                    icon: Icons.camera_alt_rounded,
                    label: 'Take Selfie',
                    colors: const [AppTheme.neonCyan, Color(0xFF3B82F6)],
                    onTap: () {
                      Navigator.pop(ctx);
                      _pickAndLaunchTool(toolType, source: ImageSource.camera);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildSourceTile({
    required IconData icon,
    required String label,
    required List<Color> colors,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              colors.first.withValues(alpha: 0.22),
              colors.last.withValues(alpha: 0.12),
            ],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.first.withValues(alpha: 0.5)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: colors),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 26),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSeeMoreSheet(String categoryTitle, List<_StylePreset> items) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.bgCardDark,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.borderSubtle,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              categoryTitle,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.15,
              ),
              itemBuilder: (_, idx) {
                final item = items[idx];
                return _buildPresetCard(
                  item,
                  width: double.infinity,
                  onTap: () {
                    Navigator.pop(ctx);
                    if (item.videoMotionType != null) {
                      _launchMagicVideoStudio(item.videoMotionType!);
                    } else if (item.tool != null) {
                      _showSourceSelector(item.tool!);
                    }
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showLimitReachedDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.bgCardDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Daily Free Limit Reached'),
        content: const Text(
          'You have used all 3 free AI edits for today. Upgrade to Pro for unlimited 4K HD edits without watermark!',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Later', style: TextStyle(color: AppTheme.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.neonPink),
            onPressed: () {
              Navigator.pop(ctx);
              _openPaywall();
            },
            child: const Text('Upgrade Pro', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _openPaywall() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PaywallScreen(isFromLogin: false)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();

    final List<Map<String, dynamic>> twoRowTools = [
      {'label': 'AI Retouch', 'icon': Icons.face_retouching_natural, 'tool': AiToolType.aiRetouch, 'badge': 'Hot'},
      {'label': 'Clarity', 'icon': Icons.hd_outlined, 'tool': AiToolType.improveClarity, 'badge': ''},
      {'label': 'AI Videos', 'icon': Icons.movie_filter_rounded, 'isVideo': true, 'badge': 'Hot'},
      {'label': 'Passport ID', 'icon': Icons.badge_rounded, 'tool': AiToolType.passportPhoto, 'badge': 'Pro'},
      {'label': 'Social Fit', 'icon': Icons.aspect_ratio_rounded, 'tool': AiToolType.socialResize, 'badge': ''},
      {'label': 'AI Restore', 'icon': Icons.history_edu_rounded, 'tool': AiToolType.aiRestore, 'badge': ''},
      {'label': 'Colorize', 'icon': Icons.palette_outlined, 'tool': AiToolType.colorize, 'badge': ''},
      {'label': 'Descratch', 'icon': Icons.auto_fix_high_rounded, 'tool': AiToolType.descratch, 'badge': ''},
      {'label': 'AI Editor', 'icon': Icons.tune_rounded, 'tool': AiToolType.aiEditor, 'badge': 'New'},
      {'label': 'Sketch Art', 'icon': Icons.draw_rounded, 'tool': AiToolType.pencilSketch, 'badge': ''},
    ];

    return Scaffold(
      floatingActionButton: _showScrollTop
          ? FloatingActionButton.small(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              onPressed: () {
                _scrollController.animateTo(
                  0,
                  duration: const Duration(milliseconds: 450),
                  curve: Curves.easeOut,
                );
              },
              child: const Icon(Icons.keyboard_arrow_up_rounded, size: 26),
            )
          : null,
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Top Header with 50% OFF Timer Pill
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                gradient: AppTheme.primaryGradient,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.auto_awesome, color: Colors.white, size: 16),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              AppConstants.appShortName,
                              style: TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          appState.isProUser
                              ? 'PRO VIP • Unlimited 4K Studio'
                              : 'Free Plan • ${appState.remainingFreeEdits} edits left today',
                          style: TextStyle(
                            color: appState.isProUser ? AppTheme.goldAccent : AppTheme.textSecondary,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!appState.isProUser)
                    OfferTimerPill(onTap: _openPaywall)
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: AppTheme.proGoldGradient,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.diamond_rounded, color: Colors.white, size: 15),
                          SizedBox(width: 4),
                          Text(
                            'PRO VIP',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),

              // 2. Hero Before/After Interactive Split Slider
              const BeforeAfterSlider(height: 220, autoAnimateDemo: true),
              const SizedBox(height: 14),

              // 3. Two Big Action Buttons: Enhance & BG Remove
              Row(
                children: [
                  Expanded(
                    child: GradientButton(
                      label: 'Enhance HD',
                      icon: Icons.auto_awesome,
                      height: 48,
                      colors: const [AppTheme.neonPurple, AppTheme.neonPink],
                      onPressed: () => _showSourceSelector(AiToolType.enhance),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GradientButton(
                      label: 'BG Remove',
                      icon: Icons.layers_clear_rounded,
                      height: 48,
                      colors: const [AppTheme.neonCyan, Color(0xFF3B82F6)],
                      onPressed: () => _showSourceSelector(AiToolType.bgRemove),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // 4. Upfoto-style 2-Row Compact 10-Icon Grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: twoRowTools.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.80,
                ),
                itemBuilder: (context, index) {
                  final item = twoRowTools[index];
                  final badge = item['badge'] as String;
                  return GestureDetector(
                    onTap: () {
                      if (item['isVideo'] == true) {
                        _launchMagicVideoStudio('3D Cinematic Zoom');
                      } else {
                        _showSourceSelector(item['tool'] as AiToolType);
                      }
                    },
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: AppTheme.bgCardDark,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppTheme.borderSubtle),
                              ),
                              child: Icon(
                                item['icon'] as IconData,
                                color: AppTheme.textPrimary,
                                size: 24,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              item['label'] as String,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        if (badge.isNotEmpty)
                          Positioned(
                            top: -4,
                            right: 2,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                              decoration: BoxDecoration(
                                color: badge == 'Hot' ? AppTheme.neonPink : AppTheme.goldAccent,
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: Text(
                                badge,
                                style: TextStyle(
                                  color: badge == 'Hot' ? Colors.white : Colors.black,
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),

              // 5. Featured AI Restore Banner Card ("Try now" Pill)
              GestureDetector(
                onTap: () => _showSourceSelector(AiToolType.aiRestore),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF27272A), Color(0xFF4C1D95)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.neonPurple.withValues(alpha: 0.45)),
                  ),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'AI Restore 🎞️',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Revive your cherished old memories',
                              style: TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Try now',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),

              // 6. Render All 8 Rich Scrollable Photo Categories
              ..._allCategories.map((cat) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionHeader(
                        title: cat.heading,
                        onSeeMore: () => _showSeeMoreSheet(cat.heading, cat.items),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 162,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: cat.items.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 12),
                          itemBuilder: (context, index) {
                            final preset = cat.items[index];
                            return _buildPresetCard(
                              preset,
                              width: 122,
                              onTap: () {
                                if (preset.videoMotionType != null) {
                                  _launchMagicVideoStudio(preset.videoMotionType!);
                                } else if (preset.tool != null) {
                                  _showSourceSelector(preset.tool!);
                                }
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required VoidCallback onSeeMore,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 17.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: onSeeMore,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: AppTheme.bgCardElevated,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.borderSubtle),
            ),
            child: const Text(
              'See more',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPresetCard(
    _StylePreset preset, {
    required double width,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        padding: preset.isPolaroidFrame ? const EdgeInsets.fromLTRB(7, 7, 7, 22) : EdgeInsets.zero,
        decoration: BoxDecoration(
          color: preset.isPolaroidFrame ? Colors.white : null,
          gradient: preset.isPolaroidFrame
              ? null
              : LinearGradient(
                  colors: preset.gradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white12),
        ),
        child: Container(
          decoration: preset.isPolaroidFrame
              ? BoxDecoration(
                  gradient: LinearGradient(
                    colors: preset.gradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                )
              : null,
          child: Stack(
            children: [
              Center(
                child: Icon(
                  preset.icon,
                  size: 48,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
              if (preset.badge.isNotEmpty)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      preset.badge,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(preset.isPolaroidFrame ? 11 : 17),
                    ),
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.85),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: Text(
                    preset.title,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
        ),
      ),
    );
  }
}

class _MagicVideoPlayerScreen extends StatefulWidget {
  final File imageFile;
  final String motionStyle;

  const _MagicVideoPlayerScreen({
    required this.imageFile,
    required this.motionStyle,
  });

  @override
  State<_MagicVideoPlayerScreen> createState() => _MagicVideoPlayerScreenState();
}

class _MagicVideoPlayerScreenState extends State<_MagicVideoPlayerScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late String _activeStyle;

  @override
  void initState() {
    super.initState();
    _activeStyle = widget.motionStyle;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _saveToGallery() async {
    try {
      await Gal.putImage(widget.imageFile.path);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Saved to Phone Gallery in HD!'),
          backgroundColor: AppTheme.successGreen,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving: $e'),
          backgroundColor: AppTheme.errorRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final styles = [
      '3D Cinematic Zoom',
      'Neon Glow Motion',
      'Royal Parallax Wave',
      'Smooth Studio Pan',
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Magic AI Video Studio')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppTheme.bgCardDark,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppTheme.neonPink.withValues(alpha: 0.5), width: 1.5),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        final t = _controller.value;
                        double scale = 1.0 + (t * 0.16);
                        double dx = 0;
                        if (_activeStyle == 'Royal Parallax Wave') {
                          dx = (t - 0.5) * 28;
                        } else if (_activeStyle == 'Smooth Studio Pan') {
                          dx = (t - 0.5) * 40;
                          scale = 1.15;
                        }

                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            Transform.translate(
                              offset: Offset(dx, 0),
                              child: Transform.scale(
                                scale: scale,
                                child: Image.file(widget.imageFile, fit: BoxFit.cover),
                              ),
                            ),
                            if (_activeStyle == 'Neon Glow Motion')
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      AppTheme.neonPurple.withValues(alpha: 0.25 * t),
                                      AppTheme.neonPink.withValues(alpha: 0.25 * (1 - t)),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                ),
                              ),
                            Positioned(
                              top: 14,
                              left: 14,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.65),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.fiber_manual_record, color: AppTheme.errorRed, size: 12),
                                    const SizedBox(width: 6),
                                    Text(
                                      'LIVE AI MOTION • $_activeStyle',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: styles.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final s = styles[index];
                    final selected = s == _activeStyle;
                    return ChoiceChip(
                      label: Text(s),
                      selected: selected,
                      selectedColor: AppTheme.neonPink,
                      backgroundColor: AppTheme.bgCardDark,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : AppTheme.textSecondary,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                      onSelected: (_) => setState(() => _activeStyle = s),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: GradientButton(
                      label: 'Save to Gallery',
                      icon: Icons.download_rounded,
                      onPressed: _saveToGallery,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    height: 54,
                    width: 54,
                    decoration: BoxDecoration(
                      color: AppTheme.bgCardElevated,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.borderSubtle),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.share_rounded, color: Colors.white),
                      onPressed: () {
                        Share.shareXFiles(
                          [XFile(widget.imageFile.path)],
                          text: 'Created with AI Photo Enhancer & Magic Video Studio 🎬✨',
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
