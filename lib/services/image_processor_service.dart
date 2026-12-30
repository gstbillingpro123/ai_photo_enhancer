import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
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

  _ProcessRequest({
    required this.bytes,
    required this.toolType,
    required this.intensity,
    required this.applyWatermark,
    required this.bgColorValue,
  });
}

class ImageProcessorService {
  static Future<File> processImage({
    required File inputFile,
    required AiToolType toolType,
    double intensity = 0.75,
    required bool isProUser,
    int bgColorValue = 0x00000000,
  }) async {
    final bytes = await inputFile.readAsBytes();
    final processedBytes = await compute(
      _runNativeImageEngine,
      _ProcessRequest(
        bytes: bytes,
        toolType: toolType,
        intensity: intensity.clamp(0.1, 1.0),
        applyWatermark: !isProUser,
        bgColorValue: bgColorValue,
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

    if (decoded.width > 1600 || decoded.height > 1600) {
      decoded = decoded.width >= decoded.height
          ? img.copyResize(decoded, width: 1600, interpolation: img.Interpolation.cubic)
          : img.copyResize(decoded, height: 1600, interpolation: img.Interpolation.cubic);
    }

    img.Image result = img.Image.from(decoded);
    final double factor = req.intensity;

    switch (req.toolType) {
      case AiToolType.enhance:
      case AiToolType.improveClarity:
        result = img.adjustColor(
          result,
          contrast: 1.0 + (0.22 * factor),
          saturation: 1.0 + (0.15 * factor),
          brightness: 1.0 + (0.04 * factor),
        );
        result = img.convolution(
          result,
          filter: [
            0, -1 * factor, 0,
            -1 * factor, 1 + (4 * factor), -1 * factor,
            0, -1 * factor, 0,
          ],
          div: 1,
        );
        break;

      case AiToolType.beautify:
      case AiToolType.aiRetouch:
        final smoothed = img.gaussianBlur(result, radius: (2 * factor).ceil().clamp(1, 3));
        result = _blendImages(result, smoothed, 0.45 * factor);
        result = img.adjustColor(
          result,
          brightness: 1.0 + (0.07 * factor),
          saturation: 1.0 + (0.10 * factor),
          gamma: 0.95,
        );
        break;

      case AiToolType.bgRemove:
        result = _smartSubjectCutout(result, factor, req.bgColorValue);
        break;

      case AiToolType.aiRestore:
        result = img.gaussianBlur(result, radius: 1);
        result = img.adjustColor(
          result,
          contrast: 1.0 + (0.28 * factor),
          saturation: 1.0 + (0.20 * factor),
          brightness: 1.03,
        );
        result = img.convolution(
          result,
          filter: [
            0, -0.6 * factor, 0,
            -0.6 * factor, 1 + (2.4 * factor), -0.6 * factor,
            0, -0.6 * factor, 0,
          ],
          div: 1,
        );
        break;

      case AiToolType.colorize:
        result = img.adjustColor(
          result,
          saturation: 1.0 + (0.65 * factor),
          contrast: 1.0 + (0.18 * factor),
          brightness: 1.04,
        );
        result = img.colorOffset(
          result,
          red: (12 * factor).round(),
          green: (5 * factor).round(),
          blue: (-6 * factor).round(),
        );
        break;

      case AiToolType.descratch:
        result = img.gaussianBlur(result, radius: (2 * factor).ceil().clamp(1, 3));
        result = img.convolution(
          result,
          filter: [
            0, -0.5, 0,
            -0.5, 3.0, -0.5,
            0, -0.5, 0,
          ],
          div: 1,
        );
        break;

      case AiToolType.aiEditor:
        result = img.adjustColor(
          result,
          contrast: 1.0 + (0.25 * factor),
          saturation: 1.0 + (0.22 * factor),
          brightness: 1.0 + (0.05 * factor),
        );
        result = img.vignette(result, start: 0.55, end: 0.95, amount: 0.35 * factor);
        break;

      case AiToolType.aiArt:
        result = img.quantize(result, numberOfColors: (28 - (12 * factor)).round().clamp(10, 32));
        result = img.adjustColor(
          result,
          saturation: 1.35,
          contrast: 1.25,
        );
        result = img.colorOffset(
          result,
          red: (14 * factor).round(),
          green: (-4 * factor).round(),
          blue: (18 * factor).round(),
        );
        break;
    }

    if (req.applyWatermark) {
      _drawFreeWatermark(result);
    }

    return Uint8List.fromList(img.encodePng(result));
  }

  static img.Image _blendImages(img.Image base, img.Image top, double alpha) {
    final out = img.Image.from(base);
    final inv = 1.0 - alpha;
    for (int y = 0; y < out.height; y++) {
      for (int x = 0; x < out.width; x++) {
        final p1 = base.getPixel(x, y);
        final p2 = top.getPixel(x, y);
        final r = (p1.r * inv + p2.r * alpha).round().clamp(0, 255);
        final g = (p1.g * inv + p2.g * alpha).round().clamp(0, 255);
        final b = (p1.b * inv + p2.b * alpha).round().clamp(0, 255);
        out.setPixelRgba(x, y, r, g, b, p1.a.toInt());
      }
    }
    return out;
  }

  static img.Image _smartSubjectCutout(img.Image src, double toleranceFactor, int bgColorValue) {
    final w = src.width;
    final h = src.height;
    final out = img.Image(width: w, height: h, numChannels: 4);

    final cornerTL = src.getPixel(2, 2);
    final cornerTR = src.getPixel(w - 3, 2);
    final bgR = ((cornerTL.r + cornerTR.r) / 2).round();
    final bgG = ((cornerTL.g + cornerTR.g) / 2).round();
    final bgB = ((cornerTL.b + cornerTR.b) / 2).round();

    final double threshold = 45.0 + (55.0 * toleranceFactor);
    final double cx = w / 2.0;
    final double cy = h / 2.0;

    final int customA = (bgColorValue >> 24) & 0xFF;
    final int customR = (bgColorValue >> 16) & 0xFF;
    final int customG = (bgColorValue >> 8) & 0xFF;
    final int customB = bgColorValue & 0xFF;

    for (int y = 0; y < h; y++) {
      for (int x = 0; x < w; x++) {
        final p = src.getPixel(x, y);
        final dr = (p.r - bgR).abs();
        final dg = (p.g - bgG).abs();
        final db = (p.b - bgB).abs();
        final colorDist = (dr + dg + db) / 3.0;

        final normX = (x - cx) / cx;
        final normY = (y - cy) / cy;
        final centerDist = (normX * normX) + (normY * normY);

        final isBackground = colorDist < threshold && centerDist > 0.28;

        if (isBackground) {
          if (customA == 0) {
            out.setPixelRgba(x, y, 0, 0, 0, 0);
          } else {
            out.setPixelRgba(x, y, customR, customG, customB, 255);
          }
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
