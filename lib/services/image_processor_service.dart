import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_selfie_segmentation/google_mlkit_selfie_segmentation.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import '../config/app_constants.dart';
import '../models/ai_tool_model.dart';

class _ProcessRequest {
  final Uint8List bytes;
  final AiToolType toolType;
  final double intensity;
  final bool applyWatermark;
  final int bgColorValue;
  final List<double>? mlMask;
  final int maskWidth;
  final int maskHeight;
  final List<double>? aiSubjectBox; // [ymin, xmin, ymax, xmax] normalized 0..1

  final double exposure;
  final double contrast;
  final double saturation;
  final double warmth;
  final double sharpen;
  final int rotationAngle;
  final String cropRatio;

  _ProcessRequest({
    required this.bytes,
    required this.toolType,
    required this.intensity,
    required this.applyWatermark,
    required this.bgColorValue,
    this.mlMask,
    this.maskWidth = 0,
    this.maskHeight = 0,
    this.aiSubjectBox,
    this.exposure = 0.0,
    this.contrast = 0.0,
    this.saturation = 0.0,
    this.warmth = 0.0,
    this.sharpen = 0.0,
    this.rotationAngle = 0,
    this.cropRatio = 'Original',
  });
}

class ImageProcessorService {
  static Future<File> processImage({
    required File inputFile,
    required AiToolType toolType,
    double intensity = 0.75,
    required bool isProUser,
    int bgColorValue = 0x00000000,
    double exposure = 0.0,
    double contrast = 0.0,
    double saturation = 0.0,
    double warmth = 0.0,
    double sharpen = 0.0,
    int rotationAngle = 0,
    String cropRatio = 'Original',
  }) async {
    final rawBytes = await inputFile.readAsBytes();
    final dir = await getApplicationDocumentsDirectory();

    final Uint8List normalizedBytes = await compute(_normalizeImageBytes, rawBytes);
    final tempInput = File('${dir.path}/ml_temp_${DateTime.now().millisecondsSinceEpoch}.jpg');
    await tempInput.writeAsBytes(normalizedBytes);

    List<double>? mlMask;
    int maskWidth = 0;
    int maskHeight = 0;
    List<double>? aiSubjectBox;

    if (toolType == AiToolType.bgRemove || toolType == AiToolType.passportPhoto) {
      // 1. Run On-Device ML Kit Neural Segmentation
      SelfieSegmenter? segmenter;
      try {
        segmenter = SelfieSegmenter(
          mode: SegmenterMode.single,
          enableRawSizeMask: false,
        );
        final inputImage = InputImage.fromFilePath(tempInput.path);
        final SegmentationMask? mask = await segmenter.processImage(inputImage);

        if (mask != null && mask.confidences.isNotEmpty) {
          mlMask = List<double>.from(mask.confidences);
          maskWidth = mask.width;
          maskHeight = mask.height;
        }
      } catch (e) {
        debugPrint('ML Kit Segmentation error: $e');
      } finally {
        await segmenter?.close();
      }

      // 2. Also detect exact main subject box via Gemini Vision if API key is configured
      aiSubjectBox = await _detectSubjectBoxWithGemini(normalizedBytes);
    }

    if (await tempInput.exists()) {
      await tempInput.delete();
    }

    final processedBytes = await compute(
      _runNativeImageEngine,
      _ProcessRequest(
        bytes: normalizedBytes,
        toolType: toolType,
        intensity: intensity.clamp(0.1, 1.0),
        applyWatermark: !isProUser,
        bgColorValue: bgColorValue,
        mlMask: mlMask,
        maskWidth: maskWidth,
        maskHeight: maskHeight,
        aiSubjectBox: aiSubjectBox,
        exposure: exposure,
        contrast: contrast,
        saturation: saturation,
        warmth: warmth,
        sharpen: sharpen,
        rotationAngle: rotationAngle,
        cropRatio: cropRatio,
      ),
    );

    final fileName = 'ai_studio_${DateTime.now().millisecondsSinceEpoch}.png';
    final outFile = File('${dir.path}/$fileName');
    await outFile.writeAsBytes(processedBytes);
    return outFile;
  }

  static Future<List<double>?> _detectSubjectBoxWithGemini(Uint8List jpegBytes) async {
    final apiKey = AppConstants.googleAiStudioApiKey.trim();
    if (apiKey.isEmpty || apiKey == 'YOUR_GOOGLE_AI_STUDIO_API_KEY') return null;

    try {
      const host = 'https://googleapis.com';
      final uri = Uri.parse('$host/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey');
      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'contents': [
                {
                  'parts': [
                    {
                      'text':
                          'Detect the main foreground person, couple, or central object in this image (ignore UI text, screenshots borders, sky, and background). Return ONLY a JSON array of 4 integers [ymin, xmin, ymax, xmax] on a 0 to 1000 scale, for example [180, 310, 740, 690].'
                    },
                    {
                      'inlineData': {
                        'mimeType': 'image/jpeg',
                        'data': base64Encode(jpegBytes),
                      }
                    }
                  ]
                }
              ],
            }),
          )
          .timeout(const Duration(seconds: 8));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final candidates = data['candidates'] as List<dynamic>?;
        final text = candidates?.first['content']['parts'][0]['text'] as String?;
        if (text != null) {
          final match = RegExp(r'\[(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\]').firstMatch(text);
          if (match != null) {
            final ymin = (int.parse(match.group(1)!) / 1000.0).clamp(0.0, 1.0);
            final xmin = (int.parse(match.group(2)!) / 1000.0).clamp(0.0, 1.0);
            final ymax = (int.parse(match.group(3)!) / 1000.0).clamp(0.0, 1.0);
            final xmax = (int.parse(match.group(4)!) / 1000.0).clamp(0.0, 1.0);
            if (ymax > ymin + 0.08 && xmax > xmin + 0.08) {
              return [ymin, xmin, ymax, xmax];
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Gemini box detection skipped: $e');
    }
    return null;
  }

  static Uint8List _normalizeImageBytes(Uint8List bytes) {
    img.Image? decoded = img.decodeImage(bytes);
    if (decoded == null) return bytes;
    decoded = img.bakeOrientation(decoded);
    if (decoded.width > 1280 || decoded.height > 1280) {
      decoded = decoded.width >= decoded.height
          ? img.copyResize(decoded, width: 1280, interpolation: img.Interpolation.cubic)
          : img.copyResize(decoded, height: 1280, interpolation: img.Interpolation.cubic);
    }
    return Uint8List.fromList(img.encodeJpg(decoded, quality: 92));
  }

  static bool _isMaskValid(List<double>? mask) {
    if (mask == null || mask.isEmpty) return false;
    int fgCount = 0;
    for (final v in mask) {
      if (v > 0.45) fgCount++;
    }
    final ratio = fgCount / mask.length;
    return ratio > 0.05 && ratio < 0.88;
  }

  static Uint8List _runNativeImageEngine(_ProcessRequest req) {
    img.Image? decoded = img.decodeImage(req.bytes);
    if (decoded == null) return req.bytes;

    if (req.toolType == AiToolType.bgRemove) {
      final cutResult = _precisionHybridCutout(
        decoded,
        mlMask: _isMaskValid(req.mlMask) ? req.mlMask : null,
        maskW: req.maskWidth,
        maskH: req.maskHeight,
        subjectBox: req.aiSubjectBox,
        sensitivity: req.intensity,
        bgColorValue: req.bgColorValue,
      );
      if (req.applyWatermark) _drawFreeWatermark(cutResult);
      return Uint8List.fromList(img.encodePng(cutResult));
    }

    if (req.toolType == AiToolType.passportPhoto) {
      const int passportBg = 0xFF1D4ED8;
      final baseCut = _precisionHybridCutout(
        decoded,
        mlMask: _isMaskValid(req.mlMask) ? req.mlMask : null,
        maskW: req.maskWidth,
        maskH: req.maskHeight,
        subjectBox: req.aiSubjectBox,
        sensitivity: 0.55,
        bgColorValue: passportBg,
      );
      final passportOut = _formatPassportCard(baseCut);
      if (req.applyWatermark) _drawFreeWatermark(passportOut);
      return Uint8List.fromList(img.encodePng(passportOut));
    }

    img.Image result = img.Image.from(decoded);
    final double factor = req.intensity;

    switch (req.toolType) {
      case AiToolType.enhance:
      case AiToolType.improveClarity:
        result = _applySafeUnsharpMask(result, amount: 0.75 * factor, radius: 2);
        result = _applySafeToneGrade(
          result,
          brightness: 1.0 + (0.04 * factor),
          contrast: 1.0 + (0.14 * factor),
          saturation: 1.0 + (0.12 * factor),
        );
        break;

      case AiToolType.beautify:
      case AiToolType.aiRetouch:
        final smoothed = img.gaussianBlur(result, radius: (3 * factor).ceil().clamp(1, 4));
        result = _skinAwareBlend(result, smoothed, 0.50 * factor);
        result = _applySafeUnsharpMask(result, amount: 0.30 * factor, radius: 1);
        result = _applySafeToneGrade(
          result,
          brightness: 1.0 + (0.06 * factor),
          contrast: 1.0 + (0.06 * factor),
          saturation: 1.0 + (0.08 * factor),
        );
        break;

      case AiToolType.socialResize:
        result = _buildSocialSquareCanvas(result, factor);
        break;

      case AiToolType.pencilSketch:
        result = _buildPencilSketchArt(result, factor);
        break;

      case AiToolType.aiRestore:
        result = img.gaussianBlur(result, radius: 1);
        result = _autoWhiteBalance(result, 0.55 * factor);
        result = _applySafeUnsharpMask(result, amount: 0.65 * factor, radius: 2);
        result = _applySafeToneGrade(
          result,
          brightness: 1.03,
          contrast: 1.0 + (0.18 * factor),
          saturation: 1.0 + (0.15 * factor),
        );
        break;

      case AiToolType.colorize:
        result = _autoWhiteBalance(result, 0.45 * factor);
        result = _applySafeToneGrade(
          result,
          brightness: 1.03,
          contrast: 1.0 + (0.14 * factor),
          saturation: 1.0 + (0.55 * factor),
          warmth: 0.15 * factor,
        );
        break;

      case AiToolType.descratch:
        result = img.gaussianBlur(result, radius: (2 * factor).ceil().clamp(1, 3));
        result = _applySafeUnsharpMask(result, amount: 0.55 * factor, radius: 2);
        break;

      case AiToolType.aiEditor:
        result = _applySafeToneGrade(
          result,
          brightness: 1.0 + (0.04 * factor),
          contrast: 1.0 + (0.20 * factor),
          saturation: 1.0 + (0.18 * factor),
        );
        break;

      case AiToolType.aiArt:
        final smoothPaint = img.gaussianBlur(result, radius: 2);
        result = img.quantize(smoothPaint, numberOfColors: (28 - (10 * factor)).round().clamp(14, 32));
        result = _applySafeToneGrade(
          result,
          brightness: 1.02,
          contrast: 1.15,
          saturation: 1.25,
        );
        break;

      case AiToolType.bgRemove:
      case AiToolType.passportPhoto:
        break;
    }

    if (req.exposure != 0.0 ||
        req.contrast != 0.0 ||
        req.saturation != 0.0 ||
        req.warmth != 0.0) {
      result = _applySafeToneGrade(
        result,
        brightness: (1.0 + req.exposure * 0.40).clamp(0.4, 1.7),
        contrast: (1.0 + req.contrast * 0.50).clamp(0.4, 1.7),
        saturation: (1.0 + req.saturation * 0.65).clamp(0.0, 1.9),
        warmth: req.warmth,
      );
    }

    if (req.sharpen > 0.05) {
      result = _applySafeUnsharpMask(result, amount: req.sharpen * 0.95, radius: 2);
    }

    if (req.rotationAngle != 0) {
      result = img.copyRotate(result, angle: req.rotationAngle);
    }

    result = _applyAspectCrop(result, req.cropRatio);

    if (req.applyWatermark) {
      _drawFreeWatermark(result);
    }

    return Uint8List.fromList(img.encodePng(result));
  }

  // Hybrid AI + ML Kit + Multi-Seed Edge Flood Background Removal
  static img.Image _precisionHybridCutout(
    img.Image src, {
    List<double>? mlMask,
    int maskW = 0,
    int maskH = 0,
    List<double>? subjectBox,
    required double sensitivity,
    required int bgColorValue,
  }) {
    final w = src.width;
    final h = src.height;
    final out = img.Image(width: w, height: h, numChannels: 4);

    final int customA = (bgColorValue >> 24) & 0xFF;
    final int customR = (bgColorValue >> 16) & 0xFF;
    final int customG = (bgColorValue >> 8) & 0xFF;
    final int customB = bgColorValue & 0xFF;

    // 1. If ML Kit produced a clean person mask, apply it directly with feathering
    if (mlMask != null && maskW > 0 && maskH > 0) {
      final double threshold = (0.35 + (sensitivity * 0.30)).clamp(0.28, 0.68);
      for (int y = 0; y < h; y++) {
        final double fy = (y * (maskH - 1)) / (h - 1).clamp(1, h);
        final int y0 = fy.floor().clamp(0, maskH - 1);
        final int y1 = (y0 + 1).clamp(0, maskH - 1);
        final double wy = fy - y0;

        for (int x = 0; x < w; x++) {
          final double fx = (x * (maskW - 1)) / (w - 1).clamp(1, w);
          final int x0 = fx.floor().clamp(0, maskW - 1);
          final int x1 = (x0 + 1).clamp(0, maskW - 1);
          final double wx = fx - x0;

          final double c00 = mlMask[y0 * maskW + x0];
          final double c10 = mlMask[y0 * maskW + x1];
          final double c01 = mlMask[y1 * maskW + x0];
          final double c11 = mlMask[y1 * maskW + x1];
          final double conf = (c00 * (1 - wx) * (1 - wy)) +
              (c10 * wx * (1 - wy)) +
              (c01 * (1 - wx) * wy) +
              (c11 * wx * wy);

          // Also clip outside Gemini subject box if available
          bool insideBox = true;
          if (subjectBox != null) {
            final nx = x / w;
            final ny = y / h;
            if (ny < subjectBox[0] - 0.03 ||
                nx < subjectBox[1] - 0.03 ||
                ny > subjectBox[2] + 0.03 ||
                nx > subjectBox[3] + 0.03) {
              insideBox = false;
            }
          }

          final p = src.getPixel(x, y);
          if (insideBox && conf >= threshold) {
            out.setPixelRgba(x, y, p.r.toInt(), p.g.toInt(), p.b.toInt(), 255);
          } else if (insideBox && conf >= threshold - 0.14) {
            final double alpha = ((conf - (threshold - 0.14)) / 0.14).clamp(0.0, 1.0);
            _writeBlendedPixel(out, x, y, p, alpha, customA, customR, customG, customB);
          } else {
            _writeBlendedPixel(out, x, y, p, 0.0, customA, customR, customG, customB);
          }
        }
      }
      return out;
    }

    // 2. Otherwise use Gemini Subject Box + Multi-Seed Color Flood Fill from borders
    final double boxYMin = subjectBox != null ? subjectBox[0] : 0.16;
    final double boxXMin = subjectBox != null ? subjectBox[1] : 0.22;
    final double boxYMax = subjectBox != null ? subjectBox[2] : 0.86;
    final double boxXMax = subjectBox != null ? subjectBox[3] : 0.78;

    final int minX = (boxXMin * w).round().clamp(0, w - 1);
    final int maxX = (boxXMax * w).round().clamp(0, w - 1);
    final int minY = (boxYMin * h).round().clamp(0, h - 1);
    final int maxY = (boxYMax * h).round().clamp(0, h - 1);

    // Core inner protection zone (center 50% of subject box)
    final int coreMinX = minX + ((maxX - minX) * 0.24).round();
    final int coreMaxX = maxX - ((maxX - minX) * 0.24).round();
    final int coreMinY = minY + ((maxY - minY) * 0.18).round();
    final int coreMaxY = maxY - ((maxY - minY) * 0.18).round();

    final isBg = Uint8List(w * h);
    final List<int> queue = [];

    // Mark everything outside the subject bounding box as background & seed flood fill
    for (int y = 0; y < h; y++) {
      for (int x = 0; x < w; x++) {
        if (x <= minX || x >= maxX || y <= minY || y >= maxY) {
          final idx = y * w + x;
          isBg[idx] = 1;
          if (x == minX || x == maxX || y == minY || y == maxY) {
            queue.add(idx);
          }
        }
      }
    }

    final double tol = 28.0 + (34.0 * (1.0 - sensitivity));
    int head = 0;
    while (head < queue.length) {
      final curr = queue[head++];
      final cx = curr % w;
      final cy = curr ~/ w;
      final cp = src.getPixel(cx, cy);

      const dx = [1, -1, 0, 0];
      const dy = [0, 0, 1, -1];
      for (int i = 0; i < 4; i++) {
        final nx = cx + dx[i];
        final ny = cy + dy[i];
        if (nx > minX && nx < maxX && ny > minY && ny < maxY) {
          // Never erase inner subject core
          if (nx >= coreMinX && nx <= coreMaxX && ny >= coreMinY && ny <= coreMaxY) {
            continue;
          }
          final nIdx = ny * w + nx;
          if (isBg[nIdx] == 0) {
            final np = src.getPixel(nx, ny);
            final diff = ((cp.r - np.r).abs() + (cp.g - np.g).abs() + (cp.b - np.b).abs()) / 3.0;
            if (diff < tol) {
              isBg[nIdx] = 1;
              queue.add(nIdx);
            }
          }
        }
      }
    }

    for (int y = 0; y < h; y++) {
      for (int x = 0; x < w; x++) {
        final p = src.getPixel(x, y);
        if (isBg[y * w + x] == 1) {
          _writeBlendedPixel(out, x, y, p, 0.0, customA, customR, customG, customB);
        } else {
          out.setPixelRgba(x, y, p.r.toInt(), p.g.toInt(), p.b.toInt(), 255);
        }
      }
    }
    return out;
  }

  static void _writeBlendedPixel(
    img.Image out,
    int x,
    int y,
    img.Pixel p,
    double alphaRatio,
    int customA,
    int customR,
    int customG,
    int customB,
  ) {
    if (alphaRatio <= 0.01) {
      if (customA == 0) {
        out.setPixelRgba(x, y, 0, 0, 0, 0);
      } else {
        out.setPixelRgba(x, y, customR, customG, customB, 255);
      }
    } else {
      if (customA == 0) {
        out.setPixelRgba(x, y, p.r.toInt(), p.g.toInt(), p.b.toInt(), (alphaRatio * 255).round());
      } else {
        final r = (p.r * alphaRatio + customR * (1 - alphaRatio)).round().clamp(0, 255);
        final g = (p.g * alphaRatio + customG * (1 - alphaRatio)).round().clamp(0, 255);
        final b = (p.b * alphaRatio + customB * (1 - alphaRatio)).round().clamp(0, 255);
        out.setPixelRgba(x, y, r, g, b, 255);
      }
    }
  }

  static img.Image _applySafeToneGrade(
    img.Image src, {
    double brightness = 1.0,
    double contrast = 1.0,
    double saturation = 1.0,
    double warmth = 0.0,
  }) {
    final out = img.Image(width: src.width, height: src.height, numChannels: 4);
    final double warmShift = warmth * 28.0;

    for (int y = 0; y < src.height; y++) {
      for (int x = 0; x < src.width; x++) {
        final p = src.getPixel(x, y);
        double r = p.r.toDouble() * brightness + warmShift;
        double g = p.g.toDouble() * brightness + (warmShift * 0.25);
        double b = p.b.toDouble() * brightness - warmShift;

        r = ((r - 128.0) * contrast) + 128.0;
        g = ((g - 128.0) * contrast) + 128.0;
        b = ((b - 128.0) * contrast) + 128.0;

        final double lum = 0.299 * r + 0.587 * g + 0.114 * b;
        r = lum + (r - lum) * saturation;
        g = lum + (g - lum) * saturation;
        b = lum + (b - lum) * saturation;

        out.setPixelRgba(
          x,
          y,
          r.round().clamp(0, 255),
          g.round().clamp(0, 255),
          b.round().clamp(0, 255),
          p.a.toInt().clamp(0, 255),
        );
      }
    }
    return out;
  }

  static img.Image _applySafeUnsharpMask(img.Image src, {required double amount, required int radius}) {
    final blurred = img.gaussianBlur(src, radius: radius);
    final out = img.Image(width: src.width, height: src.height, numChannels: 4);

    for (int y = 0; y < out.height; y++) {
      for (int x = 0; x < out.width; x++) {
        final orig = src.getPixel(x, y);
        final blur = blurred.getPixel(x, y);

        final r = (orig.r + amount * (orig.r - blur.r)).round().clamp(0, 255);
        final g = (orig.g + amount * (orig.g - blur.g)).round().clamp(0, 255);
        final b = (orig.b + amount * (orig.b - blur.b)).round().clamp(0, 255);
        out.setPixelRgba(x, y, r, g, b, orig.a.toInt().clamp(0, 255));
      }
    }
    return out;
  }

  static img.Image _applyAspectCrop(img.Image src, String ratio) {
    if (ratio == 'Original') return src;
    final w = src.width;
    final h = src.height;
    double targetRatio = w / h;
    if (ratio == '1:1') targetRatio = 1.0;
    if (ratio == '4:5') targetRatio = 4.0 / 5.0;
    if (ratio == '16:9') targetRatio = 16.0 / 9.0;
    if (ratio == '9:16') targetRatio = 9.0 / 16.0;

    int cropW = w;
    int cropH = h;
    if ((w / h) > targetRatio) {
      cropW = (h * targetRatio).round();
    } else {
      cropH = (w / targetRatio).round();
    }
    final x = ((w - cropW) ~/ 2).clamp(0, w - 1);
    final y = ((h - cropH) ~/ 2).clamp(0, h - 1);
    return img.copyCrop(src, x: x, y: y, width: cropW, height: cropH);
  }

  static img.Image _formatPassportCard(img.Image src) {
    const int targetW = 700;
    const int targetH = 900;
    const int border = 24;
    final canvas = img.Image(width: targetW, height: targetH);
    img.fill(canvas, color: img.ColorRgb8(255, 255, 255));
    final innerW = targetW - (border * 2);
    final innerH = targetH - (border * 2);
    final fitted = img.copyResize(src, width: innerW, height: innerH, interpolation: img.Interpolation.cubic);
    img.compositeImage(canvas, fitted, dstX: border, dstY: border);
    return canvas;
  }

  static img.Image _buildSocialSquareCanvas(img.Image src, double factor) {
    const int size = 1080;
    final blurredBg = img.gaussianBlur(
      img.copyResize(src, width: size, height: size, interpolation: img.Interpolation.linear),
      radius: (18 * factor).round().clamp(8, 24),
    );
    final darkenedBg = _applySafeToneGrade(blurredBg, brightness: 0.72);
    final bool isLandscape = src.width >= src.height;
    final fg = isLandscape
        ? img.copyResize(src, width: size, interpolation: img.Interpolation.cubic)
        : img.copyResize(src, height: size, interpolation: img.Interpolation.cubic);
    final dstX = (size - fg.width) ~/ 2;
    final dstY = (size - fg.height) ~/ 2;
    img.compositeImage(darkenedBg, fg, dstX: dstX, dstY: dstY);
    return darkenedBg;
  }

  static img.Image _buildPencilSketchArt(img.Image src, double factor) {
    final gray = img.grayscale(img.Image.from(src));
    final edges = img.sobel(img.Image.from(gray));
    final out = img.Image(width: src.width, height: src.height);
    for (int y = 0; y < out.height; y++) {
      for (int x = 0; x < out.width; x++) {
        final g = gray.getPixel(x, y).r;
        final e = edges.getPixel(x, y).r;
        final sketchVal = (255 - (e * (1.2 + factor))).clamp(20, 255);
        final blended = (sketchVal * 0.75 + g * 0.25).round().clamp(0, 255);
        out.setPixelRgba(x, y, blended, blended, blended, 255);
      }
    }
    return _applySafeToneGrade(out, contrast: 1.25);
  }

  static img.Image _skinAwareBlend(img.Image base, img.Image smooth, double strength) {
    final out = img.Image(width: base.width, height: base.height, numChannels: 4);
    for (int y = 0; y < out.height; y++) {
      for (int x = 0; x < out.width; x++) {
        final p1 = base.getPixel(x, y);
        final p2 = smooth.getPixel(x, y);
        final bool isSkinTone = p1.r > 85 && p1.g > 45 && p1.b > 25 && (p1.r > p1.g) && (p1.g > p1.b);
        final double alpha = isSkinTone ? strength : (strength * 0.22);
        final double inv = 1.0 - alpha;
        final r = (p1.r * inv + p2.r * alpha).round().clamp(0, 255);
        final g = (p1.g * inv + p2.g * alpha).round().clamp(0, 255);
        final b = (p1.b * inv + p2.b * alpha).round().clamp(0, 255);
        out.setPixelRgba(x, y, r, g, b, p1.a.toInt().clamp(0, 255));
      }
    }
    return out;
  }

  static img.Image _autoWhiteBalance(img.Image src, double strength) {
    double sumR = 0, sumG = 0, sumB = 0;
    int count = 0;
    for (int y = 0; y < src.height; y += 4) {
      for (int x = 0; x < src.width; x += 4) {
        final p = src.getPixel(x, y);
        sumR += p.r;
        sumG += p.g;
        sumB += p.b;
        count++;
      }
    }
    if (count == 0) return src;
    final avgR = sumR / count;
    final avgG = sumG / count;
    final avgB = sumB / count;
    final avgGray = (avgR + avgG + avgB) / 3.0;
    final scaleR = 1.0 + (((avgGray / (avgR + 1)) - 1.0) * strength).clamp(-0.22, 0.22);
    final scaleG = 1.0 + (((avgGray / (avgG + 1)) - 1.0) * strength).clamp(-0.22, 0.22);
    final scaleB = 1.0 + (((avgGray / (avgB + 1)) - 1.0) * strength).clamp(-0.22, 0.22);

    final out = img.Image(width: src.width, height: src.height, numChannels: 4);
    for (int y = 0; y < out.height; y++) {
      for (int x = 0; x < out.width; x++) {
        final p = src.getPixel(x, y);
        out.setPixelRgba(
          x,
          y,
          (p.r * scaleR).round().clamp(0, 255),
          (p.g * scaleG).round().clamp(0, 255),
          (p.b * scaleB).round().clamp(0, 255),
          p.a.toInt().clamp(0, 255),
        );
      }
    }
    return out;
  }

  static void _drawFreeWatermark(img.Image target) {
    final barHeight = (target.height * 0.06).round().clamp(28, 60);
    final startY = target.height - barHeight;
    img.fillRect(
      target,
      x1: 0,
      y1: startY,
      x2: target.width,
      y2: target.height,
      color: img.ColorRgba8(11, 11, 15, 195),
    );
    img.drawString(
      target,
      '${AppConstants.watermarkText} • FREE',
      font: img.arial24,
      x: 16,
      y: startY + ((barHeight - 24) ~/ 2).clamp(2, 20),
      color: img.ColorRgba8(248, 250, 252, 240),
    );
  }
}
