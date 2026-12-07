import 'dart:collection';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

/// Cache LRU giải mã Base64 một lần duy nhất giúp tránh giật lag UI thread khi cuộn/hover.
class _Base64MemoryCache {
  static const int _maxEntries = 100;
  static final LinkedHashMap<String, Uint8List> _cache =
      LinkedHashMap<String, Uint8List>();

  static Uint8List? decode(String dataUri) {
    final existing = _cache.remove(dataUri);
    if (existing != null) {
      _cache[dataUri] = existing;
      return existing;
    }

    try {
      final commaIndex = dataUri.indexOf(',');
      final base64Data =
          commaIndex != -1 ? dataUri.substring(commaIndex + 1) : dataUri;
      final bytes = base64Decode(base64Data);
      if (_cache.length >= _maxEntries) {
        _cache.remove(_cache.keys.first);
      }
      _cache[dataUri] = bytes;
      return bytes;
    } catch (_) {
      return null;
    }
  }
}

/// Widget hiển thị ảnh đa năng tối ưu hiệu năng:
/// - Cache giải mã Base64 (LRU) giúp không decode lặp lại khi rebuild/scroll.
/// - Hỗ trợ [cacheWidth] / [cacheHeight] giảm tải VRAM GPU khi hiển thị lưới lớn.
/// - Bật [gaplessPlayback] chống chớp ảnh khi cập nhật state.
class AppImage extends StatelessWidget {
  final String imageUrl;
  final BoxFit fit;
  final double? width;
  final double? height;
  final int? cacheWidth;
  final int? cacheHeight;
  final FilterQuality filterQuality;
  final Widget? placeholder;
  final Widget? errorWidget;

  const AppImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.cacheWidth,
    this.cacheHeight,
    this.filterQuality = FilterQuality.medium,
    this.placeholder,
    this.errorWidget,
  });

  @override
  Widget build(BuildContext context) {
    final cleanUrl = imageUrl.trim();

    if (cleanUrl.isEmpty) {
      return _buildErrorWidget();
    }

    // 1. Ảnh dạng Base64 data URI (giải mã 1 lần qua LRU Cache)
    if (cleanUrl.startsWith('data:image')) {
      final bytes = _Base64MemoryCache.decode(cleanUrl);
      if (bytes == null) return _buildErrorWidget();
      return Image.memory(
        bytes,
        fit: fit,
        width: width,
        height: height,
        cacheWidth: cacheWidth,
        cacheHeight: cacheHeight,
        gaplessPlayback: true,
        filterQuality: filterQuality,
        errorBuilder: (_, _, _) => _buildErrorWidget(),
      );
    }

    // 2. Ảnh từ URL mạng (http / https) có GPU downscale + gaplessPlayback
    return Image.network(
      cleanUrl,
      fit: fit,
      width: width,
      height: height,
      cacheWidth: cacheWidth,
      cacheHeight: cacheHeight,
      gaplessPlayback: true,
      filterQuality: filterQuality,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded || frame != null) return child;
        return placeholder ??
            Container(
              width: width,
              height: height,
              color: const Color(0xFFF1F5F9),
            );
      },
      errorBuilder: (_, _, _) => _buildErrorWidget(),
    );
  }

  Widget _buildErrorWidget() {
    return errorWidget ??
        Container(
          width: width,
          height: height,
          color: Colors.grey.shade200,
          child: const Center(
            child: Icon(
              Icons.broken_image_outlined,
              color: Colors.grey,
              size: 28,
            ),
          ),
        );
  }

  /// Tiện ích nén và thu nhỏ ảnh bytes để lưu vào Firestore vừa vặn (< 80KB)
  static Future<Uint8List> compressImage(
    Uint8List rawBytes, {
    int targetWidth = 600,
  }) async {
    try {
      final buffer = await ui.ImmutableBuffer.fromUint8List(rawBytes);
      final descriptor = await ui.ImageDescriptor.encoded(buffer);
      final codec = await descriptor.instantiateCodec(targetWidth: targetWidth);
      final frame = await codec.getNextFrame();
      final byteData =
          await frame.image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData != null) {
        return byteData.buffer.asUint8List();
      }
    } catch (_) {
      // Nếu resize bằng ImageDescriptor lỗi, thử instantiateImageCodec cổ điển
      try {
        @pragma('vm:entry-point')
        final codec = await ui.instantiateImageCodec(
          rawBytes,
          targetWidth: targetWidth,
        );
        final frame = await codec.getNextFrame();
        final byteData =
            await frame.image.toByteData(format: ui.ImageByteFormat.png);
        if (byteData != null) {
          return byteData.buffer.asUint8List();
        }
      } catch (_) {}
    }
    return rawBytes;
  }
}
