import 'package:flutter/services.dart';

/// Optional brand files you drop in yourself (not shipped in the repo):
///
/// - `assets/wardrobe_2050/logo.png`: wordmark, dark on transparent
/// - `assets/wardrobe_2050/products/<slug>_<colour>.png`: cut-out photo per colour (0–3)
/// - `assets/wardrobe_2050/products/<slug>.png`: one photo for all colours
///
/// Anything missing falls back to the typed wordmark / drawn garment.
abstract final class BrandAssets {
  static const root = 'assets/wardrobe_2050';
  static const logo = '$root/logo.png';

  static var _available = <String>{};

  /// Reads the asset manifest once so lookups below are synchronous.
  static Future<void> load() async {
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      _available = manifest.listAssets().where((a) => a.startsWith(root)).toSet();
    } catch (_) {
      _available = {};
    }
  }

  static bool get hasLogo => _available.contains(logo);

  /// Photo for a product in a colour, or null to draw it. `exact` is false
  /// when only the one-for-all photo exists (it then gets tinted).
  static ({String path, bool exact})? product(String slug, int colour) {
    final specific = '$root/products/${slug}_$colour.png';
    if (_available.contains(specific)) return (path: specific, exact: true);
    final generic = '$root/products/$slug.png';
    return _available.contains(generic) ? (path: generic, exact: false) : null;
  }
}
