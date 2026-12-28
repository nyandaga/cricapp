import 'dart:math';
import 'dart:typed_data';

/// The most common strong colour in an image (RGBA bytes) as 0xAARRGGBB.
/// Skips transparent, near-white and near-black pixels unless nothing else is
/// there; null for a fully transparent image.
int? dominantColour(Uint8List rgba) {
  final strong = <int, List<int>>{};
  final any = <int, List<int>>{};
  for (var i = 0; i + 3 < rgba.length; i += 4) {
    final r = rgba[i], g = rgba[i + 1], b = rgba[i + 2];
    if (rgba[i + 3] < 128) continue;
    final key = (r >> 4) << 8 | (g >> 4) << 4 | (b >> 4);
    final high = max(r, max(g, b)), low = min(r, min(g, b));
    for (final buckets in [any, if (high - low > 40 && high > 50) strong]) {
      final sum = buckets.putIfAbsent(key, () => [0, 0, 0, 0]);
      sum[0]++;
      sum[1] += r;
      sum[2] += g;
      sum[3] += b;
    }
  }
  final buckets = strong.isNotEmpty ? strong : any;
  if (buckets.isEmpty) return null;
  final top = buckets.values.reduce((a, b) => a[0] >= b[0] ? a : b);
  return 0xFF000000 |
      (top[1] ~/ top[0]) << 16 |
      (top[2] ~/ top[0]) << 8 |
      (top[3] ~/ top[0]);
}
