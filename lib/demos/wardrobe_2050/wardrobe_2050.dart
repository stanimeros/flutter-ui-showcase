import 'package:material_ui/material_ui.dart';

import 'brand_assets.dart';
import 'catalog.dart';
import 'theme.dart';
import 'screens/rack_screen.dart';

/// Wardrobe 2050: a shop whose catalogue is a clothing rail. Swipe the
/// rail (hangers swing), tap a piece and it lifts off into its product page.
/// Tap the wordmark to reset for another take.
class Wardrobe2050 extends StatefulWidget {
  const Wardrobe2050({super.key});

  @override
  State<Wardrobe2050> createState() => _Wardrobe2050State();
}

class _Wardrobe2050State extends State<Wardrobe2050> {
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
