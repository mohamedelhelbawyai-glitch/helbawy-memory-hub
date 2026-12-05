/// Where on screen a share sheet should point, which large screens require.
final class ShareOrigin {
  const ShareOrigin({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
  });

  final double left;
  final double top;
  final double width;
  final double height;
}
