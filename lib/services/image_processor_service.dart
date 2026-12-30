import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_selfie_segmentation/google_mlkit_selfie_segmentation.dart';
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

  // Manual Pro Studio Adjustments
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
    final bytes = await inputFile.readAsBytes();
    List<double>? mlMask;
    int maskWidth = 0;
    int maskHeight = 0;

    if (toolType == AiToolType.bgRemove || toolType == AiToolType.passportPhoto) {
      try {
        final segmenter = SelfieSegmenter(
          mode: SegmenterMode.single,
          enableRawSizeMask: true,
        );
        final inputImage = InputImage.fromFile(inputFile);
        final SegmentationMask? mask = await segmenter.processImage(inputImage);
        await segmenter.close();

        if (mask != null) {
          mlMask = mask.confidences;
          maskWidth = mask.width;
          maskHeight = mask.height;
        }
      } catch (e) {
        debugPrint('ML Kit Segmentation fallback: $e');
      }
    }

    final processedBytes = await compute(
      _runNativeImageEngine,
      _ProcessRequest(
        bytes: bytes,
        toolType: toolType,
        intensity: intensity.clamp(0.1, 1.0),
        applyWatermark: !isProUser,
        bgColorValue: bgColorValue,
        mlMask: mlMask,
        maskWidth: maskWidth,
        maskHeight: maskHeight,
        exposure: exposure,
        contrast: contrast,
        saturation: saturation,
        warmth: warmth,
        sharpen: sharpen,
        rotationAngle: rotationAngle,
        cropRatio: cropRatio,
      ),
    );

    final dir = await getApplicationDocumentsDirectory();
    final fileName = 'ai_studio_${DateTime.now().millisecondsSinceEpoch}.png';
    final outFile = File('${dir.path}/$fileName');
    await outFile.writeAsBytes(processedBytes);
    return outFile;
  }

  static Uint8List _runNativeImageEngine(_ProcessRequest req) {
    img.Image? decoded = img.decodeImage(req.bytes);
    if (decoded == null) {
      return req.bytes;
    }
    decoded = img.bakeOrientation(decoded);

    // 1. Background Removal
    if (req.toolType == AiToolType.bgRemove &&
        req.mlMask != null &&
        req.maskWidth > 0 &&
        req.maskHeight > 0) {
      img.Image cutResult = _applyMlKitMask(
        decoded,
        req.mlMask!,
        req.maskWidth,
        req.maskHeight,
        req.intensity,
        req.bgColorValue,
      );
      if (cutResult.width > 1800 || cutResult.height > 1800) {
        cutResult = cutResult.width >= cutResult.height
            ? img.copyResize(cutResult, width: 1800, interpolation: img.Interpolation.cubic)
            : img.copyResize(cutResult, height: 1800, interpolation: img.Interpolation.cubic);
      }
      if (req.applyWatermark) _drawFreeWatermark(cutResult);
      return Uint8List.fromList(img.encodePng(cutResult));
    }

    // 2. Passport Photo Maker
    if (req.toolType == AiToolType.passportPhoto) {
      img.Image baseCut = decoded;
      const int passportBg = 0xFF1D4ED8;
      if (req.mlMask != null && req.maskWidth > 0 && req.maskHeight > 0) {
        baseCut = _applyMlKitMask(
          decoded,
          req.mlMask!,
          req.maskWidth,
          req.maskHeight,
          0.65,
          passportBg,
        );
      }
      final passportOut = _formatPassportCard(baseCut);
      if (req.applyWatermark) _drawFreeWatermark(passportOut);
      return Uint8List.fromList(img.encodePng(passportOut));
    }

    if (decoded.width > 1800 || decoded.height > 1800) {
      decoded = decoded.width >= decoded.height
          ? img.copyResize(decoded, width: 1800, interpolation: img.Interpolation.cubic)
          : img.copyResize(decoded, height: 1800, interpolation: img.Interpolation.cubic);
    }

    img.Image result = img.Image.from(decoded);
    final double factor = req.intensity;

    // Apply Selected AI Mode
    switch (req.toolType) {
      case AiToolType.enhance:
      case AiToolType.improveClarity:
        result = _applyUnsharpMask(result, amount: 0.85 * factor, radius: 2);
        result = img.adjustColor(
          result,
          contrast: 1.0 + (0.18 * factor),
          saturation: 1.0 + (0.14 * factor),
          brightness: 1.0 + (0.04 * factor),
          gamma: 0.96,
        );
        break;

      case AiToolType.beautify:
      case AiToolType.aiRetouch:
        final smoothed = img.gaussianBlur(result, radius: (3 * factor).ceil().clamp(1, 4));
        result = _skinAwareBlend(result, smoothed, 0.55 * factor);
        result = _applyUnsharpMask(result, amount: 0.35 * factor, radius: 1);
        result = img.adjustColor(
          result,
          brightness: 1.0 + (0.08 * factor),
          saturation: 1.0 + (0.09 * factor),
          gamma: 0.93,
        );
        break;

      case AiToolType.bgRemove:
      case AiToolType.passportPhoto:
        result = _fallbackCenterCutout(result, factor, req.bgColorValue);
        break;

      case AiToolType.socialResize:
        result = _buildSocialSquareCanvas(result, factor);
        break;

      case AiToolType.pencilSketch:
        result = _buildPencilSketchArt(result, factor);
        break;

      case AiToolType.aiRestore:
        result = img.gaussianBlur(result, radius: 1);
        result = _autoWhiteBalance(result, 0.65 * factor);
        result = _applyUnsharpMask(result, amount: 0.75 * factor, radius: 2);
        result = img.adjustColor(
          result,
          contrast: 1.0 + (0.24 * factor),
          saturation: 1.0 + (0.18 * factor),
        );
        break;

      case AiToolType.colorize:
        result = _autoWhiteBalance(result, 0.5 * factor);
        result = img.adjustColor(
          result,
          saturation: 1.0 + (0.75 * factor),
          contrast: 1.0 + (0.16 * factor),
          brightness: 1.03,
        );
        result = img.colorOffset(
          result,
          red: (14 * factor).round(),
          green: (6 * factor).round(),
          blue: (-5 * factor).round(),
        );
        break;

      case AiToolType.descratch:
        result = img.gaussianBlur(result, radius: (2 * factor).ceil().clamp(1, 3));
        result = _applyUnsharpMask(result, amount: 0.65 * factor, radius: 2);
        break;

      case AiToolType.aiEditor:
        result = _applySCurveContrast(result, 0.55 * factor);
        result = img.adjustColor(
          result,
          saturation: 1.0 + (0.20 * factor),
          brightness: 1.0 + (0.04 * factor),
        );
        break;

      case AiToolType.aiArt:
        final smoothPaint = img.gaussianBlur(result, radius: 2);
        result = img.quantize(smoothPaint, numberOfColors: (30 - (12 * factor)).round().clamp(12, 32));
        result = _applyUnsharpMask(result, amount: 0.6 * factor, radius: 1);
        result = img.adjustColor(result, saturation: 1.32, contrast: 1.22);
        break;
    }

    // Apply Manual Pro Studio Adjustments (Exposure, Contrast, Saturation, Warmth, Sharpen)
    if (req.exposure != 0.0 || req.contrast != 0.0 || req.saturation != 0.0) {
      result = img.adjustColor(
        result,
        brightness: (1.0 + req.exposure * 0.45).clamp(0.4, 1.8),
        contrast: (1.0 + req.contrast * 0.55).clamp(0.4, 1.8),
        saturation: (1.0 + req.saturation * 0.75).clamp(0.0, 2.0),
      );
    }

    if (req.warmth != 0.0) {
      result = img.colorOffset(
        result,
        red: (req.warmth * 35).round(),
        green: (req.warmth * 8).round(),
        blue: (-req.warmth * 35).round(),
      );
    }

    if (req.sharpen > 0.05) {
      result = _applyUnsharpMask(result, amount: req.sharpen * 1.1, radius: 2);
    }

    // Apply Rotation
    if (req.rotationAngle != 0) {
      result = img.copyRotate(result, angle: req.rotationAngle);
    }

    // Apply Aspect Ratio Crop
    result = _applyAspectCrop(result, req.cropRatio);

    if (req.applyWatermark) {
      _drawFreeWatermark(result);
    }

    return Uint8List.fromList(img.encodePng(result));
  }

  static img.Image _applyAspectCrop(img.Image src, String ratio) {
    if (ratio == 'Original') return src;
    final w = src.width;
    final h = src.height;
    double targetRatio = w / h;

    if (ratio == '1:1') {
      targetRatio = 1.0;
    } else if (ratio == '4:5') {
      targetRatio = 4.0 / 5.0;
    } else if (ratio == '16:9') {
      targetRatio = 16.0 / 9.0;
    } else if (ratio == '9:16') {
      targetRatio = 9.0 / 16.0;
    }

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
    final darkenedBg = img.adjustColor(blurredBg, brightness: 0.72);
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
    return img.adjustColor(out, contrast: 1.25);
  }

  static img.Image _applyUnsharpMask(img.Image src, {required double amount, required int radius}) {
    final blurred = img.gaussianBlur(src, radius: radius);
    final out = img.Image.from(src);
    for (int y = 0; y < out.height; y++) {
      for (int x = 0; x < out.width; x++) {
        final orig = src.getPixel(x, y);
        final blur = blurred.getPixel(x, y);
        final r = (orig.r + amount * (orig.r - blur.r)).round().clamp(0, 255);
        final g = (orig.g + amount * (orig.g - blur.g)).round().clamp(0, 255);
        final b = (orig.b + amount * (orig.b - blur.b)).round().clamp(0, 255);
        out.setPixelRgba(x, y, r, g, b, orig.a.toInt());
      }
    }
    return out;
  }

  static img.Image _skinAwareBlend(img.Image base, img.Image smooth, double strength) {
    final out = img.Image.from(base);
    for (int y = 0; y < out.height; y++) {
      for (int x = 0; x < out.width; x++) {
        final p1 = base.getPixel(x, y);
        final p2 = smooth.getPixel(x, y);
        final bool isSkinTone = p1.r > 85 && p1.g > 45 && p1.b > 25 && (p1.r > p1.g) && (p1.g > p1.b);
        final double alpha = isSkinTone ? strength : (strength * 0.25);
        final double inv = 1.0 - alpha;
        final r = (p1.r * inv + p2.r * alpha).round().clamp(0, 255);
        final g = (p1.g * inv + p2.g * alpha).round().clamp(0, 255);
        final b = (p1.b * inv + p2.b * alpha).round().clamp(0, 255);
        out.setPixelRgba(x, y, r, g, b, p1.a.toInt());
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
    final scaleR = 1.0 + (((avgGray / (avgR + 1)) - 1.0) * strength).clamp(-0.25, 0.25);
    final scaleG = 1.0 + (((avgGray / (avgG + 1)) - 1.0) * strength).clamp(-0.25, 0.25);
    final scaleB = 1.0 + (((avgGray / (avgB + 1)) - 1.0) * strength).clamp(-0.25, 0.25);

    final out = img.Image.from(src);
    for (int y = 0; y < out.height; y++) {
      for (int x = 0; x < out.width; x++) {
        final p = src.getPixel(x, y);
        out.setPixelRgba(
          x,
          y,
          (p.r * scaleR).round().clamp(0, 255),
          (p.g * scaleG).round().clamp(0, 255),
          (p.b * scaleB).round().clamp(0, 255),
          p.a.toInt(),
        );
      }
    }
    return out;
  }

  static img.Image _applySCurveContrast(img.Image src, double strength) {
    final out = img.Image.from(src);
    for (int y = 0; y < out.height; y++) {
      for (int x = 0; x < out.width; x++) {
        final p = src.getPixel(x, y);
        out.setPixelRgba(
          x,
          y,
          _sCurveChannel(p.r.toInt(), strength),
          _sCurveChannel(p.g.toInt(), strength),
          _sCurveChannel(p.b.toInt(), strength),
          p.a.toInt(),
        );
      }
    }
    return out;
  }

  static int _sCurveChannel(int val, double strength) {
    final norm = val / 255.0;
    final curved = norm * norm * (3.0 - 2.0 * norm);
    final blended = norm * (1.0 - strength) + curved * strength;
    return (blended * 255.0).round().clamp(0, 255);
  }

  static img.Image _applyMlKitMask(
    img.Image src,
    List<double> mask,
    int maskW,
    int maskH,
    double sensitivity,
    int bgColorValue,
  ) {
    final w = src.width;
    final h = src.height;
    final out = img.Image(width: w, height: h, numChannels: 4);
    final double threshold = (0.30 + (sensitivity * 0.45)).clamp(0.25, 0.85);
    final int customA = (bgColorValue >> 24) & 0xFF;
    final int customR = (bgColorValue >> 16) & 0xFF;
    final int customG = (bgColorValue >> 8) & 0xFF;
    final int customB = bgColorValue & 0xFF;

    for (int y = 0; y < h; y++) {
      final my = ((y * maskH) ~/ h).clamp(0, maskH - 1);
      final rowOffset = my * maskW;
      for (int x = 0; x < w; x++) {
        final mx = ((x * maskW) ~/ w).clamp(0, maskW - 1);
        final confidence = mask[rowOffset + mx];
        final p = src.getPixel(x, y);

        if (confidence >= threshold) {
          out.setPixelRgba(x, y, p.r.toInt(), p.g.toInt(), p.b.toInt(), 255);
        } else if (confidence >= threshold - 0.12 && customA == 0) {
          final edgeAlpha = (((confidence - (threshold - 0.12)) / 0.12) * 255).round().clamp(0, 255);
          out.setPixelRgba(x, y, p.r.toInt(), p.g.toInt(), p.b.toInt(), edgeAlpha);
        } else {
          if (customA == 0) {
            out.setPixelRgba(x, y, 0, 0, 0, 0);
          } else {
            out.setPixelRgba(x, y, customR, customG, customB, 255);
          }
        }
      }
    }
    return out;
  }

  static img.Image _fallbackCenterCutout(img.Image src, double toleranceFactor, int bgColorValue) {
    final w = src.width;
    final h = src.height;
    final out = img.Image(width: w, height: h, numChannels: 4);
    final cornerTL = src.getPixel(2, 2);
    final cornerTR = src.getPixel(w - 3, 2);
    final bgR = ((cornerTL.r + cornerTR.r) / 2).round();
    final bgG = ((cornerTL.g + cornerTR.g) / 2).round();
    final bgB = ((cornerTL.b + cornerTR.b) / 2).round();
    final double threshold = 45.0 + (55.0 * toleranceFactor);
    final int customA = (bgColorValue >> 24) & 0xFF;
    final int customR = (bgColorValue >> 16) & 0xFF;
    final int customG = (bgColorValue >> 8) & 0xFF;
    final int customB = bgColorValue & 0xFF;

    for (int y = 0; y < h; y++) {
      for (int x = 0; x < w; x++) {
        final p = src.getPixel(x, y);
        final colorDist = ((p.r - bgR).abs() + (p.g - bgG).abs() + (p.b - bgB).abs()) / 3.0;
        if (colorDist < threshold) {
          out.setPixelRgba(x, y, customR, customG, customB, customA == 0 ? 0 : 255);
        } else {
          out.setPixelRgba(x, y, p.r.toInt(), p.g.toInt(), p.b.toInt(), 255);
        }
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
