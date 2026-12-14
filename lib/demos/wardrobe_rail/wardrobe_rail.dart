import 'package:material_ui/material_ui.dart';

import 'brand_assets.dart';
import 'catalog.dart';
import 'theme.dart';
import 'screens/rack_screen.dart';

/// Wardrobe Rail: a shop whose catalogue is a clothing rail. Swipe the
/// rail (hangers swing), tap a piece and it lifts off into its product page.
/// Tap the wordmark to reset for another take.
class WardrobeRail extends StatefulWidget {
  const WardrobeRail({super.key});

  @override
  State<WardrobeRail> createState() => _WardrobeRailState();
}

class _WardrobeRailState extends State<WardrobeRail> {
  final _shop = ShopState();
  var _loaded = false;

  @override
  void initState() {
    super.initState();
    BrandAssets.load().then((_) {
      if (mounted) setState(() => _loaded = true);
    });
  }

  @override
  void dispose() {
    _shop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _loaded
      ? RackScreen(shop: _shop)
      : const ColoredBox(color: F.paper, child: SizedBox.expand());
}
