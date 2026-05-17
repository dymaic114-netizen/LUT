double calculatePixelRatio(double contentHeight) {
  const targetPixelRatio = 3.0;
  const maxExportHeight = 4096.0;

  if (contentHeight <= 0) return targetPixelRatio;

  final maxRatio = maxExportHeight / contentHeight;
  return targetPixelRatio.clamp(1.0, maxRatio);
}
