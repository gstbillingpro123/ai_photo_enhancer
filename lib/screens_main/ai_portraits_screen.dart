import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../config/app_theme.dart';
import '../models/ai_tool_model.dart';
import '../screens_tools/photo_editor_screen.dart';

class AiPortraitsScreen extends StatefulWidget {
  const AiPortraitsScreen({super.key});

  @override
  State<AiPortraitsScreen> createState() => _AiPortraitsScreenState();
}

class _AiPortraitsScreenState extends State<AiPortraitsScreen> {
  final ImagePicker _picker = ImagePicker();
  bool _showAvatarIntro = true;

  static const List<Map<String, dynamic>> _portraitPacks = [
    {
      'title': 'Gold Chic 2027 ✨',
      'badge': 'HOT',
      'isCouple': false,
      'asset': 'assets/images/p1.jpg',
    },
    {
      'title': 'Couple Romantic ❤️',
      'badge': '2 FACES',
      'isCouple': true,
      'asset': 'assets/images/p4.jpg',
    },
    {
      'title': 'Vintage Film Roll 🎞️',
      'badge': 'NEW',
      'isCouple': false,
      'asset': 'assets/images/p2.jpg',
    },
    {
      'title': 'Winter Scarf Snow ❄️',
      'badge': 'TOP',
      'isCouple': false,
      'asset': 'assets/images/p5.jpg',
    },
    {
      'title': 'Royal Wedding Duo 👰',
      'badge': '2 FACES',
      'isCouple': true,
      'asset': 'assets/images/p6.jpg',
    },
    {
      'title': '3D Cartoon Studio 🎨',
      'badge': 'AI',
      'isCouple': false,
      'asset': 'assets/images/p3.jpg',
    },
  ];

  void _openPortraitStudio(Map<String, dynamic> pack) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _PortraitGeneratorDetailScreen(pack: pack),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // UpFoto-Style Fullscreen "Meet Diverse You in AI World" Welcome Collage
    if (_showAvatarIntro) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              padding: const EdgeInsets.all(10),
              physics: const NeverScrollableScrollPhysics(),
              children: [
                'assets/images/p1.jpg',
                'assets/images/p2.jpg',
                'assets/images/p3.jpg',
                'assets/images/p4.jpg',
                'assets/images/p5.jpg',
                'assets/images/p6.jpg',
              ].map((path) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(
                    path,
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  ),
                );
              }).toList(),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withValues(alpha: 0.25),
                    Colors.black.withValues(alpha: 0.96),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 26),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => setState(() => _showAvatarIntro = false),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.55),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
                      ),
                    ),
                    const Spacer(),
                    RichText(
                      text: const TextSpan(
                        style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, height: 1.15),
                        children: [
                          TextSpan(text: 'Meet Diverse ', style: TextStyle(color: Colors.white)),
                          TextSpan(text: 'You\n', style: TextStyle(color: AppTheme.neonPink)),
                          TextSpan(text: 'in AI World', style: TextStyle(color: Colors.white)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Generate AI avatars and explore your infinite possibilities!',
                      style: TextStyle(color: Colors.white70, fontSize: 14.5),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        ),
                        onPressed: () => setState(() => _showAvatarIntro = false),
                        child: Ink(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFF59E0B), Color(0xFFEC4899), Color(0xFF6366F1)],
                            ),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Center(
                            child: Text(
                              'Try now',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 17.5,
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
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Portraits', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 30),
        itemCount: _portraitPacks.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 14,
          childAspectRatio: 0.72,
        ),
        itemBuilder: (context, index) {
          final pack = _portraitPacks[index];
          return GestureDetector(
            onTap: () => _openPortraitStudio(pack),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    pack['asset'] as String,
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: pack['isCouple'] == true ? AppTheme.neonPink : AppTheme.goldAccent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        pack['badge'] as String,
                        style: TextStyle(
                          color: pack['isCouple'] == true ? Colors.white : Colors.black,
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
                      padding: const EdgeInsets.fromLTRB(10, 24, 10, 10),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.9)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                      child: Text(
                        pack['title'] as String,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PortraitGeneratorDetailScreen extends StatefulWidget {
  final Map<String, dynamic> pack;
  const _PortraitGeneratorDetailScreen({required this.pack});

  @override
  State<_PortraitGeneratorDetailScreen> createState() =>
      _PortraitGeneratorDetailScreenState();
}

class _PortraitGeneratorDetailScreenState
    extends State<_PortraitGeneratorDetailScreen> {
  final ImagePicker _picker = ImagePicker();
  File? _face1;
  File? _face2;

  Future<void> _pickFace(int slot, {ImageSource source = ImageSource.gallery}) async {
    final XFile? picked = await _picker.pickImage(source: source, imageQuality: 92);
    if (picked == null || !mounted) return;
    setState(() {
      if (slot == 1) {
        _face1 = File(picked.path);
      } else {
        _face2 = File(picked.path);
      }
    });

    final bool isCouple = widget.pack['isCouple'] == true;
    if (!isCouple && _face1 != null) {
      _proceedToGenerate(_face1!);
    }
  }

  Future<void> _useSampleModel(String assetPath) async {
    final data = await rootBundle.load(assetPath);
    final dir = await getTemporaryDirectory();
    final f = File('${dir.path}/sample_${DateTime.now().millisecondsSinceEpoch}.jpg');
    await f.writeAsBytes(data.buffer.asUint8List());
    if (!mounted) return;
    _proceedToGenerate(f);
  }

  void _proceedToGenerate(File targetFile) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PhotoEditorScreen(
          initialImage: targetFile,
          selectedTool: AiToolType.beautify,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isCouple = widget.pack['isCouple'] == true;
    final sampleAssets = [
      'assets/images/p1.jpg',
      'assets/images/p2.jpg',
      'assets/images/p4.jpg',
    ];

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(
          widget.pack['title'] as String,
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Image.asset(
                    widget.pack['asset'] as String,
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 22),
              decoration: const BoxDecoration(
                color: AppTheme.bgCardDark,
                borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isCouple) ...[
                    const Text(
                      'Choose 2 faces to generate',
                      style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _buildFaceSlot(1, _face1, 'assets/images/p1.jpg'),
                        const SizedBox(width: 16),
                        _buildFaceSlot(2, _face2, 'assets/images/p4.jpg'),
                        const Spacer(),
                        GestureDetector(
                          onTap: () {
                            final chosen = _face1 ?? _face2;
                            if (chosen != null) {
                              _proceedToGenerate(chosen);
                            } else {
                              _pickFace(1);
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                            decoration: BoxDecoration(
                              gradient: AppTheme.primaryGradient,
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: const Icon(Icons.arrow_forward_rounded, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                  const Text(
                    'All photos • Tap Try or choose from phone',
                    style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 82,
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => _pickFace(1, source: ImageSource.gallery),
                          child: Container(
                            width: 78,
                            height: 82,
                            decoration: BoxDecoration(
                              color: AppTheme.bgCardElevated,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppTheme.borderSubtle),
                            ),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_photo_alternate_rounded, color: Colors.white, size: 28),
                                SizedBox(height: 4),
                                Text('Gallery', style: TextStyle(color: Colors.white70, fontSize: 11)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ...sampleAssets.map((s) {
                          return Expanded(
                            child: GestureDetector(
                              onTap: () => _useSampleModel(s),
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
                                      Image.asset(s, fit: BoxFit.cover, alignment: Alignment.topCenter),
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFaceSlot(int slot, File? pickedFile, String previewAsset) {
    return GestureDetector(
      onTap: () => _pickFace(slot),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundImage: AssetImage(previewAsset),
          ),
          const SizedBox(width: 6),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.bgCardElevated,
              border: Border.all(
                color: pickedFile != null ? AppTheme.successGreen : Colors.white54,
                width: 2,
              ),
              image: pickedFile != null
                  ? DecorationImage(image: FileImage(pickedFile), fit: BoxFit.cover)
                  : null,
            ),
            child: pickedFile == null
                ? const Icon(Icons.person_add_alt_1_rounded, color: Colors.white70, size: 22)
                : null,
          ),
        ],
      ),
    );
  }
}
