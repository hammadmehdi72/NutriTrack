// PURPOSE:  Shows any saved photo.
// USES:     Flutter Image.
// STRATEGY: A photo may be a web link, text data or a file, so handle all three in one place.
// DOES:     Displays the photo with a loading spinner and placeholder.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// The app stores a photo reference in one of three forms:
///  * an http(s) download URL from Firebase Storage,
///  * a `data:image/...;base64,...` URL (a compressed copy kept inside the
///    Firestore document when Firebase Storage is unavailable),
///  * a local file path on this device (last-resort offline fallback).
/// These helpers turn any of them into something Flutter can draw.

final Map<String, Uint8List> _dataUrlCache = {};

Uint8List _bytesOf(String dataUrl) => _dataUrlCache.putIfAbsent(
      dataUrl,
      () => base64Decode(dataUrl.substring(dataUrl.indexOf(',') + 1)),
    );

bool isDataUrl(String? src) => src != null && src.startsWith('data:image');

/// ImageProvider for a stored photo reference, or null if it can't be shown.
ImageProvider? imageProviderFor(String? src) {
  if (src == null || src.isEmpty) return null;
  if (isDataUrl(src)) return MemoryImage(_bytesOf(src));
  if (src.startsWith('http')) return NetworkImage(src);
  if (!kIsWeb && File(src).existsSync()) return FileImage(File(src));
  return null;
}

/// Draws a stored photo reference, with a loading spinner for network images
/// and [placeholder] when there is nothing to show or it fails to load.
class AppImage extends StatelessWidget {
  final String? src;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Widget placeholder;

  const AppImage(
    this.src, {
    super.key,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.placeholder = const SizedBox.shrink(),
  });

  @override
  Widget build(BuildContext context) {
    final provider = imageProviderFor(src);
    if (provider == null) return placeholder;
    return Image(
      image: provider,
      fit: fit,
      width: width,
      height: height,
      gaplessPlayback: true,
      errorBuilder: (context, error, stack) => placeholder,
      loadingBuilder: provider is NetworkImage
          ? (context, child, progress) => progress == null
              ? child
              : Container(
                  color: Colors.grey.shade200,
                  alignment: Alignment.center,
                  child: const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
          : null,
    );
  }
}
