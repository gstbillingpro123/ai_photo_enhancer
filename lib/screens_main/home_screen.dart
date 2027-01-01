import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../config/app_constants.dart';
import '../config/app_theme.dart';
import '../models/ai_tool_model.dart';
import '../providers/app_state_provider.dart';
import '../screens_auth/paywall_screen.dart';
import '../screens_tools/bg_remover_screen.dart';
import '../screens_tools/photo_editor_screen.dart';
import '../widgets/before_after_slider.dart';
import '../widgets/offer_timer_pill.dart';
import 'ai_videos_screen.dart';

class _StylePreset {
  final String title;
  final String badge;
  final String assetPath;
  final AiToolType? tool;
  final int? videoTemplateIndex;
  final List<Color> fallbackGradient;
  final bool isPolaroidFrame;
  final bool showSplitEffect;

  const _StylePreset({
    required this.title,
    required this.badge,
    required this.assetPath,
    this.tool,
    this.videoTemplateIndex,
    required this.fallbackGradient,
    this.isPolaroidFrame = false,
    this.showSplitEffect = false,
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

  static final List<_CategoryGroup> _allCategories = _generateHundredPlusPhotoCategories();

  static List<_CategoryGroup> _generateHundredPlusPhotoCategories() {
    final categoryNames = [
      'Magic Videos 🎬',
      'Popular 🔥',
      'Trending 🔥',
      'AI Aesthetics 🌈',
      'Artistic 🎨',
      'Winter Vibe ❄️',
      'New Year & Festive 🎉',
      'Polaroid Style 📸',
      'Fantasy & Royal 👑',
      'Anime World 🦄',
      'Fashion Elite 👔',
      'Classic Studio 🎞️',
    ];

    final styleTemplates = [
      {'t': '4K Split Fix', 'b': 'HOT', 'tool': AiToolType.enhance, 'split': true, 'pol': false},
      {'t': 'Glam Portrait', 'b': 'PRO', 'tool': AiToolType.beautify, 'split': true, 'pol': false},
      {'t': '3D Cartoon AI', 'b': 'AI', 'tool': AiToolType.aiArt, 'split': false, 'pol': false},
      {'t': 'Passport ID Pro', 'b': 'ID', 'tool': AiToolType.passportPhoto, 'split': false, 'pol': false},
      {'t': 'Old Colorize', 'b': 'TOP', 'tool': AiToolType.colorize, 'split': true, 'pol': false},
      {'t': 'Pencil Sketch', 'b': 'ART', 'tool': AiToolType.pencilSketch, 'split': false, 'pol': false},
      {'t': 'Polaroid Snap', 'b': 'SNAP', 'tool': AiToolType.aiRetouch, 'split': false, 'pol': true},
      {'t': 'Super Clarity', 'b': '4K', 'tool': AiToolType.improveClarity, 'split': false, 'pol': false},
      {'t': 'Studio B&W', 'b': 'MONO', 'tool': AiToolType.aiEditor, 'split': false, 'pol': false},
    ];

    final List<_CategoryGroup> groups = [];
    int imgCounter = 1;

    for (int c = 0; c < categoryNames.length; c++) {
      final heading = categoryNames[c];
      final isVideoCat = c == 0;
      final List<_StylePreset> presets = [];

      for (int s = 0; s < styleTemplates.length; s++) {
        final st = styleTemplates[(s + c) % styleTemplates.length];
        final pIdx = ((imgCounter - 1) % 50) + 1;
        imgCounter++;

        if (isVideoCat) {
          final vIdx = s % AiVideosScreen.templates.length;
          presets.add(
            _StylePreset(
              title: AiVideosScreen.templates[vIdx].title,
              badge: 'VIDEO',
              assetPath: 'assets/images/p$pIdx.jpg',
              videoTemplateIndex: vIdx,
              fallbackGradient: const [Color(0xFF8B5CF6), Color(0xFFEC4899)],
            ),
          );
        } else {
          presets.add(
            _StylePreset(
              title: st['t'] as String,
              badge: st['b'] as String,
              assetPath: 'assets/images/p$pIdx.jpg',
              tool: st['tool'] as AiToolType,
              fallbackGradient: const [Color(0xFF1E293B), Color(0xFF4C1D95)],
              isPolaroidFrame: heading.contains('Polaroid') || (st['pol'] as bool),
              showSplitEffect: st['split'] as bool,
            ),
          );
        }
      }
      groups.add(_CategoryGroup(heading: heading, items: presets));
    }
    return groups; // 12 Categories x 9 Styles = 108 Photo & Video Cards!
  }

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
      builder: (ctx) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.75,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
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
              const SizedBox(height: 14),
              Expanded(
                child: GridView.builder(
                  itemCount: items.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.80,
                  ),
                  itemBuilder: (_, idx) {
                    final item = items[idx];
                    return _buildPresetCard(
                      item,
                      width: double.infinity,
                      onTap: () {
                        Navigator.pop(ctx);
                        if (item.videoTemplateIndex != null) {
                          AiVideosScreen.openTemplatePreview(
                            context,
                            AiVideosScreen.templates[item.videoTemplateIndex!],
                          );
                        } else if (item.tool != null) {
                          _showSourceSelector(item.tool!);
                        }
                      },
                    );
                  },
                ),
              ),
            ],
          ),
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
      {'label': 'BG Remove', 'icon': Icons.layers_clear_rounded, 'tool': AiToolType.bgRemove, 'badge': 'AI'},
      {'label': 'Passport ID', 'icon': Icons.badge_rounded, 'tool': AiToolType.passportPhoto, 'badge': 'Pro'},
      {'label': 'AI Restore', 'icon': Icons.history_edu_rounded, 'tool': AiToolType.aiRestore, 'badge': ''},
      {'label': 'Colorize', 'icon': Icons.palette_outlined, 'tool': AiToolType.colorize, 'badge': ''},
      {'label': 'Descratch', 'icon': Icons.auto_fix_high_rounded, 'tool': AiToolType.descratch, 'badge': ''},
      {'label': 'AI Editor', 'icon': Icons.tune_rounded, 'tool': AiToolType.aiEditor, 'badge': 'New'},
      {'label': 'AI Art', 'icon': Icons.brush_rounded, 'tool': AiToolType.aiArt, 'badge': ''},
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
                            'PRO',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),

              const BeforeAfterSlider(height: 235, autoAnimateDemo: true),
              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 54,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          elevation: 0,
                        ),
                        onPressed: () => _showSourceSelector(AiToolType.enhance),
                        icon: const Icon(Icons.auto_awesome, color: Colors.black, size: 22),
                        label: const Text(
                          'Enhance',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 54,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.bgCardElevated,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                            side: const BorderSide(color: AppTheme.borderSubtle),
                          ),
                          elevation: 0,
                        ),
                        onPressed: () => _showSourceSelector(AiToolType.beautify),
                        icon: const Icon(Icons.face_retouching_natural, color: Colors.white, size: 22),
                        label: const Text(
                          'Beautify',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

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
                        AiVideosScreen.openTemplatePreview(
                          context,
                          AiVideosScreen.templates.first,
                        );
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
              const SizedBox(height: 22),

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
                        height: 176,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: cat.items.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 12),
                          itemBuilder: (context, index) {
                            final preset = cat.items[index];
                            return _buildPresetCard(
                              preset,
                              width: 126,
                              onTap: () {
                                if (preset.videoTemplateIndex != null) {
                                  AiVideosScreen.openTemplatePreview(
                                    context,
                                    AiVideosScreen.templates[preset.videoTemplateIndex!],
                                  );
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
          color: preset.isPolaroidFrame ? Colors.white : AppTheme.bgCardDark,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white12),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(preset.isPolaroidFrame ? 12 : 17),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                preset.assetPath,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                errorBuilder: (_, __, ___) => Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: preset.fallbackGradient),
                  ),
                ),
              ),

              if (preset.showSplitEffect)
                Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: 0.42,
                    heightFactor: 1.0,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.28),
                        border: const Border(
                          right: BorderSide(color: Colors.white, width: 1.6),
                        ),
                      ),
                    ),
                  ),
                ),

              if (preset.videoTemplateIndex != null)
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white70, width: 1.4),
                    ),
                    child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 22),
                  ),
                ),

              if (preset.badge.isNotEmpty)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      preset.badge,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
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
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.92),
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
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.2,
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
