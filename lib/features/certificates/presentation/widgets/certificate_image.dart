import 'dart:io';

import 'package:flutter/material.dart';

import 'file_placeholder.dart';

/// An attached image in its original colors.
class CertificateImage extends StatelessWidget {
  const CertificateImage({
    super.key,
    required this.path,
    required this.onUnreadable,
    this.decodeHeight,
  });

  final String path;
  final VoidCallback onUnreadable;

  /// Decodes large images no taller than this, in logical pixels.
  final double? decodeHeight;

  @override
  Widget build(BuildContext context) {
    final height = decodeHeight;
    return Image.file(
      File(path),
      fit: BoxFit.contain,
      cacheHeight: height == null
          ? null
          : (height * MediaQuery.devicePixelRatioOf(context)).round(),
      frameBuilder: (context, image, frame, wasSynchronous) =>
          wasSynchronous || frame != null ? image : const FilePlaceholder(),
      errorBuilder: (context, error, stackTrace) {
        // Reporting changes state, which cannot happen during a build.
        WidgetsBinding.instance.addPostFrameCallback((_) => onUnreadable());
        return const FilePlaceholder();
      },
    );
  }
}
