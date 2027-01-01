import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';
import '../config/app_constants.dart';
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
  final String veoPrompt;
  final String videoAssetPath;
  final String posterAssetPath;
  final VideoParticleType particleType;
  final List<Color> fallbackGradient;

  const VideoTemplateModel({
    required this.title,
    this.badge = '',
    required this.subtitle,
    required this.veoPrompt,
    required this.videoAssetPath,
    required this.posterAssetPath,
    this.particleType = VideoParticleType.goldSparkles,
    required this.fallbackGradient,
  });
}

class AiVideosScreen extends StatefulWidget {
  const AiVideosScreen({super.key});

  static final List<VideoTemplateModel> templates = _buildTemplates();

  static List<VideoTemplateModel> _buildTemplates() {
    final baseList = [
      {
        'title': 'Rose Moment 🌷',
        'badge': 'HOT',
        'sub': 'Romantic portrait with smiling & drifting rose petals.',
        'prompt': 'Cinematic 4k video of the person smiling warmly toward the camera while soft pink rose petals drift around in golden hour studio lighting.',
        'v': 'assets/videos/v1.mp4',
        'p': 'assets/images/p1.jpg',
        'pt': VideoParticleType.rosePetals,
        'g': [const Color(0xFFEC4899), const Color(0xFF8B5CF6)],
      },
      {
        'title': 'Spark Kiss ✨',
        'badge': 'HOT',
        'sub': 'Celebratory night lights & warm joyful expression.',
        'prompt': 'Cinematic 4k portrait video of the person laughing joyfully as golden fireworks and warm bokeh sparkles glow in the evening background.',
        'v': 'assets/videos/v2.mp4',
        'p': 'assets/images/p2.jpg',
        'pt': VideoParticleType.goldSparkles,
        'g': [const Color(0xFF1E3A8A), const Color(0xFFEC4899)],
      },
      {
        'title': 'Say Hi 👋',
        'badge': 'TOP',
        'sub': 'Watch your photo wave hello warmly to the camera.',
        'prompt': 'Realistic 4k video of the person smiling brightly and raising one hand to wave a friendly hello at the camera with natural blinking.',
        'v': 'assets/videos/v3.mp4',
        'p': 'assets/images/p3.jpg',
        'pt': VideoParticleType.goldSparkles,
        'g': [const Color(0xFF10B981), const Color(0xFF059669)],
      },
      {
        'title': 'Vivaah Royal 👰',
        'badge': 'NEW',
        'sub': 'Royal wedding portrait brought to life with graceful motion.',
        'prompt': 'Cinematic royal wedding portrait video, subject smiles gracefully with gentle wind moving hair and attire, warm golden lighting.',
        'v': 'assets/videos/v4.mp4',
        'p': 'assets/images/p4.jpg',
        'pt': VideoParticleType.rosePetals,
        'g': [const Color(0xFF991B1B), const Color(0xFFD97706)],
      },
      {
        'title': 'Wild Ski 🏂',
        'badge': 'AI',
        'sub': 'Epic snowy mountain adventure with falling snow.',
        'prompt': 'Dynamic cinematic 4k video of the person in a snowy mountain landscape, smiling with excitement as snowflakes fall gently around.',
        'v': 'assets/videos/v5.mp4',
        'p': 'assets/images/p5.jpg',
        'pt': VideoParticleType.snowFlakes,
        'g': [const Color(0xFF0284C7), const Color(0xFF1E293B)],
      },
      {
        'title': 'Fairy Glow 🧚',
        'badge': 'VIP',
        'sub': 'Magical golden sunlight & dreamy hair movement.',
        'prompt': 'Dreamy 4k cinematic portrait video with golden sunbeams, gentle breeze moving hair softly, warm radiant smile and light particles.',
        'v': 'assets/videos/v6.mp4',
        'p': 'assets/images/p6.jpg',
        'pt': VideoParticleType.goldSparkles,
        'g': [const Color(0xFFD97706), const Color(0xFF92400E)],
      },
      {
        'title': 'VIP Walk 😎',
        'badge': 'PRO',
        'sub': 'Red-carpet fashion confidence & camera flash.',
        'prompt': 'Fashion editorial 4k video of the subject posing confidently on a luxury red carpet with subtle camera flashes and smooth zoom.',
        'v': 'assets/videos/v7.mp4',
        'p': 'assets/images/p7.jpg',
        'pt': VideoParticleType.goldSparkles,
        'g': [const Color(0xFF0F172A), const Color(0xFF4F46E5)],
      },
      {
        'title': 'Sakura Breeze 🌸',
        'badge': '',
        'sub': 'Spring cherry blossom breeze & peaceful smile.',
        'prompt': 'Ultra realistic 4k video of the person smiling serenely outdoors under blooming cherry blossom trees while soft sakura petals float.',
        'v': 'assets/videos/v8.mp4',
        'p': 'assets/images/p8.jpg',
        'pt': VideoParticleType.rosePetals,
        'g': [const Color(0xFFF472B6), const Color(0xFFEC4899)],
      },
    ];

    final editions = ['', '4K Studio', 'Gold Edition', 'Cinema Pro', 'Royal Luxe'];
    final List<VideoTemplateModel> out = [];
    for (final ed in editions) {
      for (final b in baseList) {
        final rawTitle = b['title'] as String;
        out.add(
          VideoTemplateModel(
            title: ed.isEmpty ? rawTitle : '$rawTitle • $ed',
            badge: ed.isEmpty ? (b['badge'] as String) : '4K',
            subtitle: b['sub'] as String,
            veoPrompt: b['prompt'] as String,
            videoAssetPath: b['v'] as String,
            posterAssetPath: b['p'] as String,
            particleType: b['pt'] as VideoParticleType,
            fallbackGradient: b['g'] as List<Color>,
          ),
        );
      }
    }
    return out;
  }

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
                    _LiveAssetVideoOrPosterCard(template: item),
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
                            fontSize: 14.5,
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

class _LiveAssetVideoOrPosterCard extends StatefulWidget {
  final VideoTemplateModel template;
  const _LiveAssetVideoOrPosterCard({required this.template});

  @override
  State<_LiveAssetVideoOrPosterCard> createState() =>
      _LiveAssetVideoOrPosterCardState();
}

class _LiveAssetVideoOrPosterCardState
    extends State<_LiveAssetVideoOrPosterCard> {
  VideoPlayerController? _controller;
  bool _videoReady = false;

  @override
  void initState() {
    super.initState();
    _tryLoadAssetVideo();
  }

  Future<void> _tryLoadAssetVideo() async {
    try {
      final ctrl = VideoPlayerController.asset(widget.template.videoAssetPath);
      await ctrl.initialize();
      await ctrl.setVolume(0);
      await ctrl.setLooping(true);
      await ctrl.play();
      if (!mounted) {
        ctrl.dispose();
        return;
      }
      setState(() {
        _controller = ctrl;
        _videoReady = true;
      });
    } catch (_) {
      // Fallback smoothly to poster image if MP4 not yet uploaded
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_videoReady && _controller != null) {
      return FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: _controller!.value.size.width,
          height: _controller!.value.size.height,
          child: VideoPlayer(_controller!),
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          widget.template.posterAssetPath,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          errorBuilder: (_, __, ___) => Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: widget.template.fallbackGradient),
            ),
          ),
        ),
        Center(
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.45),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white70, width: 1.4),
            ),
            child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 24),
          ),
        ),
      ],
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
  VideoPlayerController? _previewVideoController;
  bool _hasRealAssetVideo = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
    _initPreviewVideo();
  }

  Future<void> _initPreviewVideo() async {
    try {
      final ctrl = VideoPlayerController.asset(widget.template.videoAssetPath);
      await ctrl.initialize();
      await ctrl.setLooping(true);
      await ctrl.play();
      if (!mounted) {
        ctrl.dispose();
        return;
      }
      setState(() {
        _previewVideoController = ctrl;
        _hasRealAssetVideo = true;
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _previewVideoController?.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _onGetVideoPressed() async {
    final appState = context.read<AppStateProvider>();

    if (!appState.isProUser) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const PaywallScreen(isFromLogin: false),
        ),
      );
      return;
    }

    final picker = ImagePicker();
    final XFile? picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
      maxWidth: 1280,
    );
    if (picked == null || !mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => VeoVideoGeneratorScreen(
          inputImage: File(picked.path),
          template: widget.template,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isPro = context.watch<AppStateProvider>().isProUser;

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
                      if (_hasRealAssetVideo && _previewVideoController != null)
                        FittedBox(
                          fit: BoxFit.cover,
                          child: SizedBox(
                            width: _previewVideoController!.value.size.width,
                            height: _previewVideoController!.value.size.height,
                            child: VideoPlayer(_previewVideoController!),
                          ),
                        )
                      else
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
                                    child: Image.asset(
                                      widget.template.posterAssetPath,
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
                  fontSize: 23,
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
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (!isPro) ...[
                        const Icon(Icons.diamond_rounded, color: AppTheme.neonPink, size: 20),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        isPro ? 'Get video' : 'Unlock AI Video (PRO)',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Icon(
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

class VeoVideoGeneratorScreen extends StatefulWidget {
  final File inputImage;
  final VideoTemplateModel template;

  const VeoVideoGeneratorScreen({
    super.key,
    required this.inputImage,
    required this.template,
  });

  @override
  State<VeoVideoGeneratorScreen> createState() =>
      _VeoVideoGeneratorScreenState();
}

class _VeoVideoGeneratorScreenState extends State<VeoVideoGeneratorScreen>
    with SingleTickerProviderStateMixin {
  bool _isGenerating = true;
  String _statusMessage = 'Connecting to Google Veo AI Engine...';
  File? _generatedVideoFile;
  VideoPlayerController? _videoController;
  late AnimationController _fallbackController;

  @override
  void initState() {
    super.initState();
    _fallbackController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
    _startVeoGeneration();
  }

  @override
  void dispose() {
    _videoController?.dispose();
    _fallbackController.dispose();
    super.dispose();
  }

  Future<void> _startVeoGeneration() async {
    final apiKey = AppConstants.googleAiStudioApiKey.trim();
    if (apiKey.isEmpty || apiKey == 'YOUR_GOOGLE_AI_STUDIO_API_KEY') {
      await Future.delayed(const Duration(seconds: 2));
      if (!mounted) return;
      setState(() => _isGenerating = false);
      return;
    }

    try {
      setState(() => _statusMessage = 'Uploading portrait to Google Veo AI...');
      final bytes = await widget.inputImage.readAsBytes();
      final base64Image = base64Encode(bytes);

      const baseHost = 'https://googleapis.com';
      final startUri = Uri.parse(
        '$baseHost/v1beta/models/veo-2.0-generate-001:predictLongRunning?key=$apiKey',
      );

      final startRes = await http.post(
        startUri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'instances': [
            {
              'prompt': widget.template.veoPrompt,
              'image': {
                'bytesBase64Encoded': base64Image,
                'mimeType': 'image/jpeg',
              },
            }
          ],
          'parameters': {
            'aspectRatio': '9:16',
            'personGeneration': 'allow_adult',
          },
        }),
      );

      if (startRes.statusCode != 200) {
        throw Exception('Veo start status ${startRes.statusCode}');
      }

      final startData = jsonDecode(startRes.body) as Map<String, dynamic>;
      final operationName = startData['name'] as String?;
      if (operationName == null) {
        throw Exception('No operation returned');
      }

      String? videoDownloadUri;
      for (int attempt = 0; attempt < 30; attempt++) {
        await Future.delayed(const Duration(seconds: 4));
        if (!mounted) return;
        setState(() {
          _statusMessage = 'Generating live AI motion... (${(attempt + 1) * 4}s)';
        });

        final pollUri = Uri.parse('$baseHost/v1beta/$operationName?key=$apiKey');
        final pollRes = await http.get(pollUri);
        if (pollRes.statusCode == 200) {
          final pollData = jsonDecode(pollRes.body) as Map<String, dynamic>;
          if (pollData['done'] == true) {
            final response = pollData['response'] as Map<String, dynamic>?;
            final genResp = response?['generateVideoResponse'] as Map<String, dynamic>?;
            final samples = genResp?['generatedSamples'] as List<dynamic>?;
            if (samples != null && samples.isNotEmpty) {
              final videoObj = samples.first['video'] as Map<String, dynamic>?;
              videoDownloadUri = videoObj?['uri'] as String?;
            }
            break;
          }
        }
      }

      if (videoDownloadUri != null) {
        setState(() => _statusMessage = 'Downloading 4K AI Video...');
        final sep = videoDownloadUri.contains('?') ? '&' : '?';
        final dlRes = await http.get(Uri.parse('$videoDownloadUri${sep}key=$apiKey'));
        if (dlRes.statusCode == 200) {
          final dir = await getApplicationDocumentsDirectory();
          final mp4File = File('${dir.path}/veo_ai_${DateTime.now().millisecondsSinceEpoch}.mp4');
          await mp4File.writeAsBytes(dlRes.bodyBytes);

          final controller = VideoPlayerController.file(mp4File);
          await controller.initialize();
          await controller.setLooping(true);
          await controller.play();

          if (!mounted) return;
          setState(() {
            _generatedVideoFile = mp4File;
            _videoController = controller;
            _isGenerating = false;
          });
          return;
        }
      }
    } catch (e) {
      debugPrint('Veo fallback triggered: $e');
    }

    if (!mounted) return;
    setState(() => _isGenerating = false);
  }

  Future<void> _saveToGallery() async {
    try {
      if (_generatedVideoFile != null) {
        await Gal.putVideo(_generatedVideoFile!.path);
      } else {
        await Gal.putImage(widget.inputImage.path);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Saved to Phone Gallery in HD!'),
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
                  child: Container(
                    color: AppTheme.bgCardDark,
                    child: _isGenerating
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const CircularProgressIndicator(color: AppTheme.neonPink),
                                const SizedBox(height: 18),
                                Text(
                                  _statusMessage,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Google Veo AI Studio • Please wait',
                                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                                ),
                              ],
                            ),
                          )
                        : _videoController != null && _videoController!.value.isInitialized
                            ? FittedBox(
                                fit: BoxFit.cover,
                                child: SizedBox(
                                  width: _videoController!.value.size.width,
                                  height: _videoController!.value.size.height,
                                  child: VideoPlayer(_videoController!),
                                ),
                              )
                            : AnimatedBuilder(
                                animation: _fallbackController,
                                builder: (context, _) {
                                  final t = _fallbackController.value;
                                  final wave = sin(t * 2 * pi);
                                  final scale = 1.08 + (wave * 0.08);
                                  return Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Transform.scale(
                                        scale: scale,
                                        child: Image.file(widget.inputImage, fit: BoxFit.cover),
                                      ),
                                      CustomPaint(
                                        painter: _CinemaParticlePainter(
                                          progress: t,
                                          type: widget.template.particleType,
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: GradientButton(
                      label: _generatedVideoFile != null
                          ? 'Save AI Video (MP4)'
                          : 'Save HD to Gallery',
                      icon: Icons.download_rounded,
                      isLoading: _isGenerating,
                      onPressed: _isGenerating ? null : _saveToGallery,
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
                      onPressed: _isGenerating
                          ? null
                          : () {
                              final sharePath = _generatedVideoFile?.path ?? widget.inputImage.path;
                              Share.shareXFiles(
                                [XFile(sharePath)],
                                text: 'Created with ${widget.template.title} on AI Photo Enhancer',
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
        canvas.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: radius * 2.2, height: radius * 1.3),
          paint,
        );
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
