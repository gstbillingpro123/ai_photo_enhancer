import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import '../config/app_constants.dart';
import '../config/app_theme.dart';
import '../models/ai_tool_model.dart';
import '../providers/app_state_provider.dart';
import '../screens_auth/paywall_screen.dart';
import '../screens_tools/bg_remover_screen.dart';
import '../screens_tools/photo_editor_screen.dart';
import '../services/remote_catalog_service.dart';
import '../widgets/before_after_slider.dart';
import '../widgets/offer_timer_pill.dart';
import '../widgets/watch_ad_dialog.dart';
import 'ai_videos_screen.dart';
import 'my_creations_screen.dart';
import 'profile_screen.dart';

class _StylePreset {
  final String title;
  final String badge;
  final String assetPath;
  final int remoteIndex;
  final AiToolType? tool;
  final int? videoTemplateIndex;
  final List<Color> fallbackGradient;
  final bool isPolaroidFrame;
  final bool showSplitEffect;

  const _StylePreset({
    required this.title,
    required this.badge,
    required this.assetPath,
    this.remoteIndex = 0,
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
  bool _showStickyBar = false;

  double _cardSplitPos = 0.48;
  bool _cardSplitRight = true;
  Timer? _cardSplitTimer;

  static final List<_CategoryGroup> _allCategories = _buildUpFotoCategories();

  static String _getToolDisplayName(AiToolType type) {
    switch (type) {
      case AiToolType.enhance:
        return 'Enhance';
      case AiToolType.beautify:
        return 'Beautify';
      case AiToolType.aiRetouch:
        return 'AI Retouch';
      case AiToolType.improveClarity:
        return 'Improve Clarity';
      case AiToolType.bgRemove:
        return 'BG Remove';
      case AiToolType.passportPhoto:
        return 'Passport ID';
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
      case AiToolType.socialResize:
        return 'Social Resize';
      case AiToolType.pencilSketch:
        return 'Pencil Sketch';
    }
  }

  static List<_CategoryGroup> _buildUpFotoCategories() {
    return [
      _CategoryGroup(
        heading: 'Magic Videos 🎬',
        items: [
          _StylePreset(
            title: 'Rose Moment 🌷',
            badge: 'HOT',
            assetPath: 'assets/images/p1.jpg',
            remoteIndex: 0,
            videoTemplateIndex: 0,
            fallbackGradient: const [Color(0xFF8B5CF6), Color(0xFFEC4899)],
          ),
          _StylePreset(
            title: 'Spark Kiss ✨',
            badge: 'HOT',
            assetPath: 'assets/images/p2.jpg',
            remoteIndex: 1,
            videoTemplateIndex: 1,
            fallbackGradient: const [Color(0xFF06B6D4), Color(0xFF3B82F6)],
          ),
          _StylePreset(
            title: 'Say Hi 👋',
            badge: 'TOP',
            assetPath: 'assets/images/p3.jpg',
            remoteIndex: 2,
            videoTemplateIndex: 2,
            fallbackGradient: const [Color(0xFF10B981), Color(0xFF059669)],
          ),
          _StylePreset(
            title: 'Vivaah Royal 👰',
            badge: 'NEW',
            assetPath: 'assets/images/p4.jpg',
            remoteIndex: 3,
            videoTemplateIndex: 3,
            fallbackGradient: const [Color(0xFFF59E0B), Color(0xFFEF4444)],
          ),
        ],
      ),
      _CategoryGroup(
        heading: 'Popular 🔥',
        items: [
          _StylePreset(
            title: '4K Split Fix',
            badge: 'HOT',
            assetPath: 'assets/images/p2.jpg',
            remoteIndex: 1,
            tool: AiToolType.enhance,
            fallbackGradient: const [Color(0xFF8B5CF6), Color(0xFFEC4899)],
            showSplitEffect: true,
          ),
          _StylePreset(
            title: '3D Cartoon AI',
            badge: 'AI',
            assetPath: 'assets/images/p3.jpg',
            remoteIndex: 2,
            tool: AiToolType.aiArt,
            fallbackGradient: const [Color(0xFFF59E0B), Color(0xFFEF4444)],
            showSplitEffect: true,
          ),
          _StylePreset(
            title: 'Glam Portrait',
            badge: 'PRO',
            assetPath: 'assets/images/p1.jpg',
            remoteIndex: 0,
            tool: AiToolType.beautify,
            fallbackGradient: const [Color(0xFFEC4899), Color(0xFF8B5CF6)],
            showSplitEffect: true,
          ),
          _StylePreset(
            title: 'Passport ID Pro',
            badge: 'ID',
            assetPath: 'assets/images/p6.jpg',
            remoteIndex: 5,
            tool: AiToolType.passportPhoto,
            fallbackGradient: const [Color(0xFF2563EB), Color(0xFF06B6D4)],
            showSplitEffect: true,
          ),
        ],
      ),
      _CategoryGroup(
        heading: 'Trending 🔥',
        items: [
          _StylePreset(
            title: 'Studio Gentleman',
            badge: 'TOP',
            assetPath: 'assets/images/p4.jpg',
            remoteIndex: 3,
            tool: AiToolType.aiRetouch,
            fallbackGradient: const [Color(0xFF334155), Color(0xFF09090B)],
          ),
          _StylePreset(
            title: '90s Anime',
            badge: 'RETRO',
            assetPath: 'assets/images/p5.jpg',
            remoteIndex: 4,
            tool: AiToolType.aiArt,
            fallbackGradient: const [Color(0xFFF43F5E), Color(0xFFFB923C)],
          ),
          _StylePreset(
            title: 'Super Clarity',
            badge: '4K',
            assetPath: 'assets/images/p2.jpg',
            remoteIndex: 1,
            tool: AiToolType.improveClarity,
            fallbackGradient: const [Color(0xFF1E3A8A), Color(0xFF38BDF8)],
            showSplitEffect: true,
          ),
        ],
      ),
      _CategoryGroup(
        heading: 'AI Aesthetics 🌈',
        items: [
          _StylePreset(
            title: 'Anime Princess',
            badge: 'HOT',
            assetPath: 'assets/images/p5.jpg',
            remoteIndex: 4,
            tool: AiToolType.aiArt,
            fallbackGradient: const [Color(0xFFEC4899), Color(0xFFF472B6)],
          ),
          _StylePreset(
            title: 'Pixar 3D Art',
            badge: 'NEW',
            assetPath: 'assets/images/p3.jpg',
            remoteIndex: 2,
            tool: AiToolType.aiArt,
            fallbackGradient: const [Color(0xFFD97706), Color(0xFF78350F)],
          ),
          _StylePreset(
            title: 'Neon Glow',
            badge: 'PRO',
            assetPath: 'assets/images/p2.jpg',
            remoteIndex: 1,
            tool: AiToolType.aiEditor,
            fallbackGradient: const [Color(0xFF312E81), Color(0xFF1E1B4B)],
          ),
        ],
      ),
      _CategoryGroup(
        heading: 'Polaroid Style 📸',
        items: [
          _StylePreset(
            title: 'Memory Frame',
            badge: 'SNAP',
            assetPath: 'assets/images/p1.jpg',
            remoteIndex: 0,
            tool: AiToolType.aiRestore,
            fallbackGradient: const [Color(0xFF991B1B), Color(0xFFB45309)],
            isPolaroidFrame: true,
          ),
          _StylePreset(
            title: 'Classic Restore',
            badge: 'OLD',
            assetPath: 'assets/images/p4.jpg',
            remoteIndex: 3,
            tool: AiToolType.colorize,
            fallbackGradient: const [Color(0xFFD97706), Color(0xFF111827)],
            isPolaroidFrame: true,
          ),
          _StylePreset(
            title: 'Corporate Headshot',
            badge: 'ID',
            assetPath: 'assets/images/p6.jpg',
            remoteIndex: 5,
            tool: AiToolType.passportPhoto,
            fallbackGradient: const [Color(0xFF334155), Color(0xFF09090B)],
            isPolaroidFrame: true,
          ),
        ],
      ),
    ];
  }

  @override
  void initState() {
    super.initState();
    _syncLiveAssets();
    _cardSplitTimer = Timer.periodic(const Duration(milliseconds: 45), (_) {
      if (!mounted) return;
      setState(() {
        if (_cardSplitRight) {
          _cardSplitPos += 0.012;
          if (_cardSplitPos >= 0.78) _cardSplitRight = false;
        } else {
          _cardSplitPos -= 0.012;
          if (_cardSplitPos <= 0.22) _cardSplitRight = true;
        }
      });
    });
    _scrollController.addListener(() {
      final offset = _scrollController.offset;
      if (offset > 280 && !_showStickyBar) {
        setState(() => _showStickyBar = true);
      } else if (offset <= 280 && _showStickyBar) {
        setState(() => _showStickyBar = false);
      }
      if (offset > 380 && !_showScrollTop) {
        setState(() => _showScrollTop = true);
      } else if (offset <= 380 && _showScrollTop) {
        setState(() => _showScrollTop = false);
      }
    });
  }

  Future<void> _syncLiveAssets() async {
    await RemoteCatalogService.syncCatalog();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _cardSplitTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _launchWithFile(
    AiToolType toolType,
    File file, {
    bool skipAd = false,
  }) async {
    final appState = context.read<AppStateProvider>();
    if (!appState.canPerformEdit) {
      _showLimitReachedDialog();
      return;
    }

    if (!skipAd && !appState.isProUser) {
      final watched = await WatchAdGate.ensureAdWatchedOrPro(
        context,
        isProUser: appState.isProUser,
        actionLabel: _getToolDisplayName(toolType),
      );
      if (!watched || !mounted) return;
    }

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

  Future<void> _pickAndLaunchTool(
    AiToolType toolType, {
    ImageSource source = ImageSource.gallery,
    bool skipAd = false,
  }) async {
    final XFile? picked = await _picker.pickImage(
      source: source,
      imageQuality: 95,
    );
    if (picked == null || !mounted) return;
    await _launchWithFile(toolType, File(picked.path), skipAd: skipAd);
  }

  Future<void> _tryDemoModelAsset(AiToolType toolType, String assetPath) async {
    try {
      final data = await rootBundle.load(assetPath);
      final dir = await getTemporaryDirectory();
      final f = File('${dir.path}/try_model_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await f.writeAsBytes(data.buffer.asUint8List());
      if (!mounted) return;
      await _launchWithFile(toolType, f);
    } catch (_) {}
  }

  // UpFoto-Style Demo Page with "Try" Sample Portraits + Gallery + Camera
  void _openToolDemoSheet(
    AiToolType toolType, {
    String? customTitle,
    String? demoAsset,
  }) {
    final title = customTitle ?? _getToolDisplayName(toolType);
    final isPro = context.read<AppStateProvider>().isProUser;
    final sampleModels = [
      'assets/images/p1.jpg',
      'assets/images/p2.jpg',
      'assets/images/p4.jpg',
    ];

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
              onPressed: () => Navigator.pop(ctx),
            ),
            title: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20),
            ),
            centerTitle: true,
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 6, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: BeforeAfterSlider(
                      height: double.infinity,
                      autoAnimateDemo: true,
                      demoAssetPath: demoAsset ?? 'assets/images/p1.jpg',
                      demoTitle: '',
                      demoSubtitle: '',
                    ),
                  ),
                  const SizedBox(height: 14),

                  // UpFoto-style "All photos" + Camera + "Try" Sample Models Row
                  const Text(
                    'All photos • Try with sample or upload yours',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 76,
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            Navigator.pop(ctx);
                            _pickAndLaunchTool(toolType, source: ImageSource.camera);
                          },
                          child: Container(
                            width: 72,
                            height: 76,
                            decoration: BoxDecoration(
                              color: AppTheme.bgCardElevated,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppTheme.borderSubtle),
                            ),
                            child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 28),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ...sampleModels.map((mAsset) {
                          return Expanded(
                            child: GestureDetector(
                              onTap: () {
                                Navigator.pop(ctx);
                                _tryDemoModelAsset(toolType, mAsset);
                              },
                              child: Container(
                                margin: const EdgeInsets.only(left: 6),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: Colors.white24),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(13),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Image.asset(
                                        mAsset,
                                        fit: BoxFit.cover,
                                        alignment: Alignment.topCenter,
                                      ),
                                      Align(
                                        alignment: Alignment.bottomCenter,
                                        child: Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.symmetric(vertical: 2),
                                          color: Colors.black.withValues(alpha: 0.65),
                                          child: const Text(
                                            'Try',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  GestureDetector(
                    onTap: () {
                      Navigator.pop(ctx);
                      _pickAndLaunchTool(toolType, source: ImageSource.gallery);
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFF59E0B), Color(0xFFEC4899), Color(0xFF8B5CF6)],
                        ),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.photo_library_rounded, color: Colors.white, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'Choose Photo • $title',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                          if (!isPro) ...[
                            const SizedBox(height: 2),
                            const Text(
                              'Watch an ad',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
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
                          final vList = AiVideosScreen.templates;
                          AiVideosScreen.openTemplatePreview(
                            context,
                            vList[item.videoTemplateIndex! % vList.length],
                          );
                        } else if (item.tool != null) {
                          _openToolDemoSheet(
                            item.tool!,
                            customTitle: item.title,
                            demoAsset: item.assetPath,
                          );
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
          'You have used all free AI edits for today. Upgrade to Pro for unlimited 4K HD edits without watermark or ads!',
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
        child: Stack(
          children: [
            SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 36),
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
                                  child: const Icon(Icons.auto_awesome, color: Colors.white, size: 15),
                                ),
                                const SizedBox(width: 7),
                                const Flexible(
                                  child: Text(
                                    AppConstants.appShortName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: AppTheme.textPrimary,
                                      fontSize: 18.5,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              appState.isProUser
                                  ? 'PRO VIP • Unlimited 4K Studio'
                                  : 'Free Plan • ${appState.remainingFreeEdits} edits left today',
                              style: TextStyle(
                                color: appState.isProUser ? AppTheme.goldAccent : AppTheme.textSecondary,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!appState.isProUser)
                            OfferTimerPill(onTap: _openPaywall)
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                gradient: AppTheme.proGoldGradient,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.diamond_rounded, color: Colors.white, size: 14),
                                  SizedBox(width: 4),
                                  Text(
                                    'PRO',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const MyCreationsScreen()),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppTheme.bgCardElevated,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppTheme.borderSubtle),
                              ),
                              child: const Icon(Icons.photo_library_outlined, color: Colors.white, size: 18),
                            ),
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const ProfileScreen()),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppTheme.bgCardElevated,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppTheme.borderSubtle),
                              ),
                              child: const Icon(Icons.settings_outlined, color: Colors.white, size: 18),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Auto-cycling Hero Slider (Enhance -> AI Filters -> AI Portraits -> AI Videos)
                  const BeforeAfterSlider(
                    height: 235,
                    autoAnimateDemo: true,
                    cycleHeroSlides: true,
                  ),
                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 56,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                              elevation: 0,
                            ),
                            onPressed: () => _openToolDemoSheet(
                              AiToolType.enhance,
                              demoAsset: 'assets/images/p1.jpg',
                            ),
                            icon: const Icon(Icons.auto_awesome, color: Colors.black, size: 22),
                            label: const Text(
                              'Enhance',
                              style: TextStyle(
                                fontSize: 16.5,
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
                          height: 56,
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
                            onPressed: () => _openToolDemoSheet(
                              AiToolType.beautify,
                              demoAsset: 'assets/images/p2.jpg',
                            ),
                            icon: const Icon(Icons.face_retouching_natural, color: Colors.white, size: 22),
                            label: const Text(
                              'Beautify',
                              style: TextStyle(
                                fontSize: 16.5,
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
                            _openToolDemoSheet(item['tool'] as AiToolType);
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
                                      final vList = AiVideosScreen.templates;
                                      AiVideosScreen.openTemplatePreview(
                                        context,
                                        vList[preset.videoTemplateIndex! % vList.length],
                                      );
                                    } else if (preset.tool != null) {
                                      _openToolDemoSheet(
                                        preset.tool!,
                                        customTitle: preset.title,
                                        demoAsset: preset.assetPath,
                                      );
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

            // UpFoto-Style Sticky Top Quick-Tool Bar when scrolling down
            if (_showStickyBar)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0B0B0F).withValues(alpha: 0.96),
                    border: const Border(
                      bottom: BorderSide(color: AppTheme.borderSubtle),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildMiniTopTool(Icons.auto_awesome, 'Enhance', AiToolType.enhance),
                      _buildMiniTopTool(Icons.face_retouching_natural, 'Beautify', AiToolType.beautify),
                      _buildMiniTopTool(Icons.layers_clear_rounded, 'BG Remove', AiToolType.bgRemove),
                      _buildMiniTopTool(Icons.hd_outlined, 'Clarity', AiToolType.improveClarity),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniTopTool(IconData icon, String label, AiToolType tool) {
    return GestureDetector(
      onTap: () => _openToolDemoSheet(tool),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.bgCardElevated,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.borderSubtle),
            ),
            child: Icon(icon, color: Colors.white, size: 18),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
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
    final liveUrls = RemoteCatalogService.liveImageUrls;
    final String? networkImg = liveUrls.isNotEmpty
        ? liveUrls[preset.remoteIndex % liveUrls.length]
        : null;

    Widget buildClearPhoto() {
      if (networkImg != null) {
        return Image.network(
          networkImg,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          errorBuilder: (_, __, ___) => _buildAssetImage(preset),
        );
      }
      return _buildAssetImage(preset);
    }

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
              // Right half: Clear 4K AI Result
              buildClearPhoto(),

              // Left half: Real Grayscale Before Split Slider (Just like UpFoto Popular!)
              if (preset.showSplitEffect)
                ClipRect(
                  clipper: _CardSplitClipper(factor: _cardSplitPos),
                  child: ColorFiltered(
                    colorFilter: const ColorFilter.matrix(<double>[
                      0.33, 0.33, 0.33, 0, -12,
                      0.33, 0.33, 0.33, 0, -12,
                      0.33, 0.33, 0.33, 0, -12,
                      0, 0, 0, 1, 0,
                    ]),
                    child: buildClearPhoto(),
                  ),
                ),

              if (preset.showSplitEffect)
                Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: _cardSplitPos,
                    heightFactor: 1.0,
                    child: Container(
                      decoration: const BoxDecoration(
                        border: Border(
                          right: BorderSide(color: Colors.white, width: 1.8),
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

  Widget _buildAssetImage(_StylePreset preset) {
    return Image.asset(
      preset.assetPath,
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      errorBuilder: (_, __, ___) => Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: preset.fallbackGradient),
        ),
      ),
    );
  }
}

class _CardSplitClipper extends CustomClipper<Rect> {
  final double factor;
  _CardSplitClipper({required this.factor});

  @override
  Rect getClip(Size size) {
    return Rect.fromLTRB(0, 0, size.width * factor, size.height);
  }

  @override
  bool shouldReclip(covariant _CardSplitClipper oldClipper) {
    return oldClipper.factor != factor;
  }
}
