import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../config/app_theme.dart';
import '../providers/app_state_provider.dart';
import '../screens_auth/paywall_screen.dart';
import '../widgets/gradient_button.dart';
import '../widgets/offer_timer_pill.dart';

enum VideoParticleType { none, rosePetals, goldSparkles, snowFlakes, neonHearts }

class VideoTemplateModel {
  final String title;
  final String badge;
  final String subtitle;
  final String previewImageUrl;
  final VideoParticleType particleType;
  final bool requiresTwoPhotos;
  final List<Color> fallbackGradient;

  const VideoTemplateModel({
    required this.title,
    this.badge = '',
    required this.subtitle,
    required this.previewImageUrl,
    this.particleType = VideoParticleType.goldSparkles,
    this.requiresTwoPhotos = false,
    required this.fallbackGradient,
  });
}

class AiVideosScreen extends StatefulWidget {
  const AiVideosScreen({super.key});

  static const List<VideoTemplateModel> templates = [
    VideoTemplateModel(
      title: 'Rose Moment 🌷',
      badge: 'HOT',
      subtitle: 'Upload two photos and bring your love story to life.',
      previewImageUrl: 'https://unsplash.com',
      particleType: VideoParticleType.rosePetals,
      requiresTwoPhotos: true,
      fallbackGradient: [Color(0xFFEC4899), Color(0xFF8B5CF6)],
    ),
    VideoTemplateModel(
      title: 'Spark Kiss ✨',
      badge: 'HOT',
      subtitle: 'As fireworks burst, our romantic moment shines.',
      previewImageUrl: 'https://unsplash.com',
      particleType: VideoParticleType.goldSparkles,
      requiresTwoPhotos: true,
      fallbackGradient: [Color(0xFF1E3A8A), Color(0xFFEC4899)],
    ),
    VideoTemplateModel(
      title: 'Vivaah 👰',
      badge: 'TOP',
      subtitle: 'Royal Indian wedding portrait brought to life in 4K motion.',
      previewImageUrl: 'https://unsplash.com',
      particleType: VideoParticleType.rosePetals,
      requiresTwoPhotos: true,
      fallbackGradient: [Color(0xFF991B1B), Color(0xFFD97706)],
    ),
    VideoTemplateModel(
      title: 'Wild Ski 🏂',
      badge: 'NEW',
      subtitle: 'Surprise! Epic mountain snow adventure motion reel.',
      previewImageUrl: 'https://unsplash.com',
      particleType: VideoParticleType.snowFlakes,
      fallbackGradient: [Color(0xFF0284C7), Color(0xFF1E293B)],
    ),
    VideoTemplateModel(
      title: 'Wedding 👰',
      subtitle: 'Timeless bridal romance with floating golden lights.',
      previewImageUrl: 'https://unsplash.com',
      particleType: VideoParticleType.goldSparkles,
      requiresTwoPhotos: true,
      fallbackGradient: [Color(0xFF831843), Color(0xFF4C1D95)],
    ),
    VideoTemplateModel(
      title: 'Couple 💑',
      subtitle: 'Turn your favorite couple snapshot into a cinema reel.',
      previewImageUrl: 'https://unsplash.com',
      particleType: VideoParticleType.neonHearts,
      requiresTwoPhotos: true,
      fallbackGradient: [Color(0xFFBE185D), Color(0xFFF43F5E)],
    ),
    VideoTemplateModel(
      title: 'Mermaid 🧜‍♀️',
      subtitle: 'Ocean breeze & coastal dream motion portrait.',
      previewImageUrl: 'https://unsplash.com',
      particleType: VideoParticleType.goldSparkles,
      fallbackGradient: [Color(0xFF06B6D4), Color(0xFF3B82F6)],
    ),
    VideoTemplateModel(
      title: 'Revive 🎞️',
      subtitle: 'Bring cherished vintage family memories back to life.',
      previewImageUrl: 'https://unsplash.com',
      particleType: VideoParticleType.goldSparkles,
      fallbackGradient: [Color(0xFF78350F), Color(0xFFB45309)],
    ),
    VideoTemplateModel(
      title: 'Fairy Glow 🧚',
      subtitle: 'Golden sunlit aura and magical bokeh motion.',
      previewImageUrl: 'https://unsplash.com',
      particleType: VideoParticleType.goldSparkles,
      fallbackGradient: [Color(0xFFD97706), Color(0xFF92400E)],
    ),
    VideoTemplateModel(
      title: 'Wish 🎂',
      subtitle: 'Celebrate golden birthday moments with glowing sparkles.',
      previewImageUrl: 'https://unsplash.com',
      particleType: VideoParticleType.goldSparkles,
      fallbackGradient: [Color(0xFFF59E0B), Color(0xFFEF4444)],
    ),
    VideoTemplateModel(
      title: 'Duck Dance 👧',
      subtitle: 'Cute playful motion animation for kids & family.',
      previewImageUrl: 'https://unsplash.com',
      particleType: VideoParticleType.neonHearts,
      fallbackGradient: [Color(0xFFEC4899), Color(0xFFF472B6)],
    ),
    VideoTemplateModel(
      title: 'Say Hi 👋',
      subtitle: 'Warm smiling greeting video from your favorite photo.',
      previewImageUrl: 'https://unsplash.com',
      particleType: VideoParticleType.goldSparkles,
      fallbackGradient: [Color(0xFF10B981), Color(0xFF059669)],
    ),
    VideoTemplateModel(
      title: 'Puppy 🐶',
      subtitle: 'Heartwarming sunny moments with your furry friend.',
      previewImageUrl: 'https://unsplash.com',
      particleType: VideoParticleType.neonHearts,
      fallbackGradient: [Color(0xFF059669), Color(0xFF10B981)],
    ),
    VideoTemplateModel(
      title: 'Mr. Right 🥰',
      subtitle: 'Romantic sunset embrace with drifting rose petals.',
      previewImageUrl: 'https://unsplash.com',
      particleType: VideoParticleType.rosePetals,
      requiresTwoPhotos: true,
      fallbackGradient: [Color(0xFFDB2777), Color(0xFF9333EA)],
    ),
    VideoTemplateModel(
      title: 'Dream Girl 😘',
      subtitle: 'Soft cinematic portrait pan with dreamy light.',
      previewImageUrl: 'https://unsplash.com',
      particleType: VideoParticleType.neonHearts,
      fallbackGradient: [Color(0xFF8B5CF6), Color(0xFFEC4899)],
    ),
    VideoTemplateModel(
      title: 'Victory Kiss 🥳',
      subtitle: 'Stadium celebration & championship glory reel.',
      previewImageUrl: 'https://unsplash.com',
      particleType: VideoParticleType.goldSparkles,
      fallbackGradient: [Color(0xFFEAB308), Color(0xFF16A34A)],
    ),
    VideoTemplateModel(
      title: 'Cleopatra 👑',
      subtitle: 'Royal golden crown & desert queen transformation.',
      previewImageUrl: 'https://unsplash.com',
      particleType: VideoParticleType.goldSparkles,
      fallbackGradient: [Color(0xFFB45309), Color(0xFF78350F)],
    ),
    VideoTemplateModel(
      title: 'Emoji Me 👋',
      subtitle: 'Fun high-five & cheerful family motion clip.',
      previewImageUrl: 'https://unsplash.com',
      particleType: VideoParticleType.goldSparkles,
      fallbackGradient: [Color(0xFF2563EB), Color(0xFF06B6D4)],
    ),
    VideoTemplateModel(
      title: 'Cowgirl 🤠',
      subtitle: 'Western studio spotlight & dramatic camera zoom.',
      previewImageUrl: 'https://unsplash.com',
      particleType: VideoParticleType.rosePetals,
      fallbackGradient: [Color(0xFF7C2D12), Color(0xFF18181B)],
    ),
    VideoTemplateModel(
      title: 'Skyfall 🦅',
      subtitle: 'Sunset freedom & dramatic slow-motion pan.',
      previewImageUrl: 'https://unsplash.com',
      particleType: VideoParticleType.goldSparkles,
      fallbackGradient: [Color(0xFFEA580C), Color(0xFF1E1B4B)],
    ),
    VideoTemplateModel(
      title: 'Titan Rush 🦸',
      subtitle: 'Action superhero city skyline motion effect.',
      previewImageUrl: 'https://unsplash.com',
      particleType: VideoParticleType.goldSparkles,
      fallbackGradient: [Color(0xFF1E293B), Color(0xFFDC2626)],
    ),
    VideoTemplateModel(
      title: 'Luxury Car 🚘',
      subtitle: 'VIP supercar & executive lifestyle motion.',
      previewImageUrl: 'https://unsplash.com',
      particleType: VideoParticleType.goldSparkles,
      fallbackGradient: [Color(0xFF18181B), Color(0xFF3F3F46)],
    ),
    VideoTemplateModel(
      title: 'VIP Walk 😎',
      subtitle: 'Nightlife red-carpet paparazzi flash motion.',
      previewImageUrl: 'https://unsplash.com',
      particleType: VideoParticleType.goldSparkles,
      fallbackGradient: [Color(0xFF0F172A), Color(0xFF4F46E5)],
    ),
    VideoTemplateModel(
      title: 'Rain Kiss 💏',
      subtitle: 'Romantic evening rain & warm city bokeh.',
      previewImageUrl: 'https://unsplash.com',
      particleType: VideoParticleType.rosePetals,
      requiresTwoPhotos: true,
      fallbackGradient: [Color(0xFF312E81), Color(0xFFBE185D)],
    ),
    VideoTemplateModel(
      title: 'Sakura 🌸',
      subtitle: 'Drifting cherry blossom petals in spring breeze.',
      previewImageUrl: 'https://unsplash.com',
      particleType: VideoParticleType.rosePetals,
      fallbackGradient: [Color(0xFFF472B6), Color(0xFFEC4899)],
    ),
    VideoTemplateModel(
      title: 'Snow Run 🎿',
      subtitle: 'Winter wonderland snowstorm motion adventure.',
      previewImageUrl: 'https://unsplash.com',
      particleType: VideoParticleType.snowFlakes,
      fallbackGradient: [Color(0xFF0369A1), Color(0xFF1E3A8A)],
    ),
    VideoTemplateModel(
      title: 'Frost Wolf 🐺',
      subtitle: 'Northern lights & mystical winter companion.',
      previewImageUrl: 'https://unsplash.com',
      particleType: VideoParticleType.snowFlakes,
      fallbackGradient: [Color(0xFF0F172A), Color(0xFF06B6D4)],
    ),
    VideoTemplateModel(
      title: 'Champion 🏆',
      subtitle: 'Golden trophy & stadium spotlight victory.',
      previewImageUrl: 'https://unsplash.com',
      particleType: VideoParticleType.goldSparkles,
      fallbackGradient: [Color(0xFFB45309), Color(0xFF111827)],
    ),
    VideoTemplateModel(
      title: 'Private Jet 🛩️',
      subtitle: 'First-class luxury travel motion showcase.',
      previewImageUrl: 'https://unsplash.com',
      particleType: VideoParticleType.goldSparkles,
      fallbackGradient: [Color(0xFF334155), Color(0xFF0F172A)],
    ),
    VideoTemplateModel(
      title: 'Beach Trip 🏝️',
      subtitle: 'Tropical paradise waves & golden hour glow.',
      previewImageUrl: 'https://unsplash.com',
      particleType: VideoParticleType.goldSparkles,
      fallbackGradient: [Color(0xFF0284C7), Color(0xFFF59E0B)],
    ),
  ];

  static void openTemplatePreview(BuildContext context, VideoTemplateModel template) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VideoTemplatePreviewScreen(template: template),
      ),
    );
  }

  @override
  State<AiVideosScreen> createState() => _AiVideosScreenState();
}

class _AiVideosScreenState extends State<AiVideosScreen> {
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

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();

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
      appBar: AppBar(
        title: const Text(
          'AI Videos',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
        ),
        actions: [
          if (!appState.isProUser)
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: Center(
                child: OfferTimerPill(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PaywallScreen(isFromLogin: false),
                      ),
                    );
                  },
                ),
              ),
            )
          else
            Container(
              margin: const EdgeInsets.only(right: 14, top: 12, bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 12),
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
      body: GridView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 36),
        itemCount: AiVideosScreen.templates.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 14,
          childAspectRatio: 0.72,
        ),
        itemBuilder: (context, index) {
          final item = AiVideosScreen.templates[index];
          return GestureDetector(
            onTap: () => AiVideosScreen.openTemplatePreview(context, item),
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.bgCardDark,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(19),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      item.previewImageUrl,
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                      errorBuilder: (_, __, ___) => Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: item.fallbackGradient),
                        ),
                      ),
                    ),
                    if (item.badge.isNotEmpty)
                      Positioned(
                        top: 10,
                        left: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: item.badge == 'HOT' ? AppTheme.neonPink : AppTheme.goldAccent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            item.badge,
                            style: TextStyle(
                              color: item.badge == 'HOT' ? Colors.white : Colors.black,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(12, 26, 12, 12),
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
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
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
        },
      ),
    );
  }
}

class VideoTemplatePreviewScreen extends StatefulWidget {
  final VideoTemplateModel template;

  const VideoTemplatePreviewScreen({super.key, required this.template});

  @override
  State<VideoTemplatePreviewScreen> createState() =>
      _VideoTemplatePreviewScreenState();
}

class _VideoTemplatePreviewScreenState extends State<VideoTemplatePreviewScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _onGetVideoPressed() async {
    final appState = context.read<AppStateProvider>();
    if (!appState.canPerformEdit) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const PaywallScreen(isFromLogin: false),
        ),
      );
      return;
    }

    final picker = ImagePicker();
    final XFile? first = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 95,
    );
    if (first == null || !mounted) return;

    File? secondFile;
    if (widget.template.requiresTwoPhotos) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Select 2nd photo for couple/dual-motion video (or cancel for 1 photo)'),
          duration: Duration(seconds: 2),
        ),
      );
      final XFile? second = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 95,
      );
      if (second != null) {
        secondFile = File(second.path);
      }
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => GeneratedAiVideoResultScreen(
          primaryImage: File(first.path),
          secondaryImage: secondFile,
          template: widget.template,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
          child: Column(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AnimatedBuilder(
                        animation: _animController,
                        builder: (context, _) {
                          final wave = sin(_animController.value * 2 * pi);
                          final scale = 1.08 + (wave * 0.08);
                          final dx = wave * 14;
                          return Stack(
                            fit: StackFit.expand,
                            children: [
                              Transform.translate(
                                offset: Offset(dx, 0),
                                child: Transform.scale(
                                  scale: scale,
                                  child: Image.network(
                                    widget.template.previewImageUrl,
                                    fit: BoxFit.cover,
                                    alignment: Alignment.topCenter,
                                    errorBuilder: (_, __, ___) => Container(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: widget.template.fallbackGradient,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              CustomPaint(
                                painter: _CinemaParticlePainter(
                                  progress: _animController.value,
                                  type: widget.template.particleType,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      Positioned(
                        top: 14,
                        left: 14,
                        child: GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.55),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                widget.template.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  widget.template.subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 13.5,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    elevation: 0,
                  ),
                  onPressed: _onGetVideoPressed,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(width: 18),
                      Text(
                        'Get video',
                        style: TextStyle(
                          fontSize: 17.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(width: 12),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: Colors.black,
                        size: 17,
                      ),
                    ],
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

class GeneratedAiVideoResultScreen extends StatefulWidget {
  final File primaryImage;
  final File? secondaryImage;
  final VideoTemplateModel template;

  const GeneratedAiVideoResultScreen({
    super.key,
    required this.primaryImage,
    this.secondaryImage,
    required this.template,
  });

  @override
  State<GeneratedAiVideoResultScreen> createState() =>
      _GeneratedAiVideoResultScreenState();
}

class _GeneratedAiVideoResultScreenState
    extends State<GeneratedAiVideoResultScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _saveToGallery() async {
    try {
      await Gal.putImage(widget.primaryImage.path);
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
    return Scaffold(
      appBar: AppBar(title: Text(widget.template.title)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) {
                      final t = _controller.value;
                      final wave = sin(t * 2 * pi);
                      final scale = 1.08 + (wave * 0.09);
                      final dx = wave * 16;

                      // Smooth cross-fade opacity if user uploaded 2 photos
                      final double secondOpacity = widget.secondaryImage == null
                          ? 0.0
                          : ((sin((t - 0.25) * 2 * pi) + 1) / 2).clamp(0.0, 1.0);

                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          Transform.translate(
                            offset: Offset(dx, 0),
                            child: Transform.scale(
                              scale: scale,
                              child: Image.file(widget.primaryImage, fit: BoxFit.cover),
                            ),
                          ),
                          if (widget.secondaryImage != null)
                            Opacity(
                              opacity: secondOpacity,
                              child: Transform.translate(
                                offset: Offset(-dx, 0),
                                child: Transform.scale(
                                  scale: 1.16 - (wave * 0.07),
                                  child: Image.file(widget.secondaryImage!, fit: BoxFit.cover),
                                ),
                              ),
                            ),
                          CustomPaint(
                            painter: _CinemaParticlePainter(
                              progress: t,
                              type: widget.template.particleType,
                            ),
                          ),
                          Positioned(
                            top: 14,
                            left: 14,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.65),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.fiber_manual_record,
                                      color: AppTheme.errorRed, size: 12),
                                  const SizedBox(width: 6),
                                  Text(
                                    '60FPS AI REEL • ${widget.template.title}',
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
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: GradientButton(
                      label: 'Save HD to Gallery',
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
                          [XFile(widget.primaryImage.path)],
                          text:
                              'Created with ${widget.template.title} on AI Photo Enhancer 🎬✨',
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

// 60FPS Floating Cinema Particle Engine (Rose Petals, Gold Bokeh, Snowflakes, Neon Hearts)
class _CinemaParticlePainter extends CustomPainter {
  final double progress;
  final VideoParticleType type;

  _CinemaParticlePainter({required this.progress, required this.type});

  @override
  void paint(Canvas canvas, Size size) {
    if (type == VideoParticleType.none) return;
    final paint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < 26; i++) {
      final seedX = ((i * 73) % 100) / 100.0;
      final speed = 0.6 + ((i % 5) * 0.18);
      final rawY = (progress * speed + (i * 0.13)) % 1.0;

      final double y = type == VideoParticleType.neonHearts
          ? size.height * (1.0 - rawY)
          : size.height * rawY;
      final double x = (size.width * seedX) + sin((progress * 2 * pi) + i) * 18;
      final double radius = 3.0 + (i % 4) * 1.8;

      if (type == VideoParticleType.rosePetals) {
        paint.color = const Color(0xFFF43F5E).withValues(alpha: 0.72);
        canvas.drawOval(Rect.fromCenter(center: Offset(x, y), width: radius * 2.2, height: radius * 1.3), paint);
      } else if (type == VideoParticleType.snowFlakes) {
        paint.color = Colors.white.withValues(alpha: 0.85);
        canvas.drawCircle(Offset(x, y), radius * 0.9, paint);
      } else if (type == VideoParticleType.neonHearts) {
        paint.color = const Color(0xFFEC4899).withValues(alpha: 0.75);
        canvas.drawCircle(Offset(x, y), radius * 1.2, paint);
      } else {
        paint.color = const Color(0xFFFACC15).withValues(alpha: 0.68);
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CinemaParticlePainter oldDelegate) => true;
}
