import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';

import '../../../../utils/style/app_colors.dart';
import '../../../../utils/style/app_dimensions.dart';
import 'file_placeholder.dart';

/// Draws PDF files. Pages are white paper in both themes, with no color filter.
class CertificatePdfViews {
  const CertificatePdfViews();

  /// The first page, fitted into the space given.
  Widget preview({required String path, required VoidCallback onUnreadable}) =>
      _FirstPage(key: ValueKey(path), path: path, onUnreadable: onUnreadable);

  /// All pages, scrolled vertically, with pinch to zoom.
  Widget pages({
    required String path,
    required void Function(int page, int total) onPageShown,
    required VoidCallback onUnreadable,
  }) => _AllPages(
    key: ValueKey(path),
    path: path,
    onPageShown: onPageShown,
    onUnreadable: onUnreadable,
  );
}

class _FirstPage extends StatefulWidget {
  const _FirstPage({super.key, required this.path, required this.onUnreadable});

  final String path;
  final VoidCallback onUnreadable;

  @override
  State<_FirstPage> createState() => _FirstPageState();
}

class _FirstPageState extends State<_FirstPage> {
  static const _paper = '#FFFFFF';

  PdfPageImage? _image;
  bool _isRendering = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isRendering) return;
    _isRendering = true;
    _render(MediaQuery.devicePixelRatioOf(context));
  }

  /// Rendered at the size it is shown, not at the size of the page.
  Future<void> _render(double pixelRatio) async {
    try {
      final document = await PdfDocument.openFile(widget.path);
      try {
        final page = await document.getPage(1);
        try {
          final height = AppSizes.filePreviewHeight * pixelRatio;
          final image = await page.render(
            width: page.width * height / page.height,
            height: height,
            format: PdfPageImageFormat.png,
            backgroundColor: _paper,
          );
          if (!mounted) return;
          if (image == null) {
            widget.onUnreadable();
          } else {
            setState(() => _image = image);
          }
        } finally {
          await page.close();
        }
      } finally {
        await document.close();
      }
    } catch (_) {
      if (mounted) widget.onUnreadable();
    }
  }

  @override
  Widget build(BuildContext context) {
    final image = _image;
    return image == null
        ? const FilePlaceholder()
        : Image.memory(image.bytes, fit: BoxFit.contain);
  }
}

class _AllPages extends StatefulWidget {
  const _AllPages({
    super.key,
    required this.path,
    required this.onPageShown,
    required this.onUnreadable,
  });

  final String path;
  final void Function(int page, int total) onPageShown;
  final VoidCallback onUnreadable;

  @override
  State<_AllPages> createState() => _AllPagesState();
}

class _AllPagesState extends State<_AllPages> {
  late final Future<PdfDocument> _document = PdfDocument.openFile(widget.path);
  late final _controller = PdfControllerPinch(document: _document);

  @override
  void dispose() {
    _controller.dispose();
    _document.then((document) => document.close()).ignore();
    super.dispose();
  }

  void _showPage(int page) {
    final total = _controller.pagesCount;
    if (total != null) widget.onPageShown(page, total);
  }

  @override
  Widget build(BuildContext context) {
    return PdfViewPinch(
      controller: _controller,
      onDocumentLoaded: (_) => _showPage(_controller.page),
      onPageChanged: _showPage,
      onDocumentError: (_) => widget.onUnreadable(),
      backgroundDecoration: const BoxDecoration(color: AppColors.gray0),
    );
  }
}
