import 'package:material_ui/material_ui.dart';

import 'widgets/garment_painter.dart';

class Product {
  const Product({
    required this.slug,
    required this.name,
    required this.word,
    required this.category,
    required this.price,
    required this.type,
    required this.tagline,
    required this.colors,
    this.bar = true,
  });

  /// File name stem for the product photo, see `BrandAssets`.
  final String slug;
  final String name;

  /// Giant word behind the garment on the product screen.
  final String word;
  final String category;
  final double price;

  /// Drawn fallback when there is no photo.
  final GarmentType type;
  final String tagline;

  /// Swatches. With a single photo, swatch 0 is the photo as shot and the
  /// others recolour it.
  final List<(String, Color)> colors;

  /// Whether a photo hangs over the wooden hanger bar (shouldered pieces) or
  /// straight from the hook (strappy dresses).
  final bool bar;
}

const categories = ['Outerwear', 'Tops', 'Dresses'];

const sizes = ['XS', 'S', 'M', 'L', 'XL'];

/// Photos: product shots from the public Polyvore dataset (Marqo/polyvore on
/// Hugging Face), cut out with scripts/prep_garments.swift. Kept local
/// (gitignored), for a personal showcase video only.
const catalog = <Product>[
  Product(
    slug: 'coat',
    name: 'Wool Blend Coat',
    word: 'COAT',
    category: 'Outerwear',
    price: 129.95,
    type: GarmentType.coat,
    tagline: 'Wool blend, notch lapel, relaxed fit.',
    colors: [
      ('Camel', Color(0xFFB8804A)),
      ('Charcoal', Color(0xFF4A4A52)),
      ('Black', Color(0xFF1F1F21)),
      ('Ecru', Color(0xFFE6DCCB)),
    ],
  ),
  Product(
    slug: 'db_coat',
    name: 'Double-Breasted Coat',
    word: 'COAT',
    category: 'Outerwear',
    price: 149.95,
    type: GarmentType.coat,
    tagline: 'Structured wool, peak lapel, button front.',
    colors: [
      ('Camel', Color(0xFFC49A6C)),
      ('Navy', Color(0xFF2B3550)),
      ('Grey', Color(0xFF8E8E92)),
      ('Bottle', Color(0xFF2F5D4A)),
    ],
  ),
  Product(
    slug: 'wrap_coat',
    name: 'Belted Wrap Coat',
    word: 'WRAP',
    category: 'Outerwear',
    price: 159.95,
    type: GarmentType.coat,
    tagline: 'Soft wool, tie belt, dropped shoulder.',
    colors: [
      ('Ecru', Color(0xFFE6DCCB)),
      ('Camel', Color(0xFFB8804A)),
      ('Black', Color(0xFF1F1F21)),
      ('Sage', Color(0xFF9AAA92)),
    ],
  ),
  Product(
    slug: 'black_coat',
    name: 'Long Tailored Coat',
    word: 'TAILORED',
    category: 'Outerwear',
    price: 179.95,
    type: GarmentType.coat,
    tagline: 'Longline, clean lapel, concealed buttons.',
    colors: [
      ('Black', Color(0xFF1F1F21)),
      ('Camel', Color(0xFFB8804A)),
      ('Grey', Color(0xFF8E8E92)),
      ('Navy', Color(0xFF2B3550)),
    ],
  ),
  Product(
    slug: 'tux_blazer',
    name: 'Tuxedo Blazer',
    word: 'BLAZER',
    category: 'Tops',
    price: 89.95,
    type: GarmentType.coat,
    tagline: 'Satin lapel, single button, sharp shoulder.',
    colors: [
      ('Black', Color(0xFF1F1F21)),
      ('Ivory', Color(0xFFEFE9DD)),
      ('Navy', Color(0xFF2B3550)),
      ('Bordeaux', Color(0xFF6E1F2E)),
    ],
  ),
  Product(
    slug: 'grey_knit',
    name: 'Oversized Cashmere Sweater',
    word: 'CASHMERE',
    category: 'Tops',
    price: 99.95,
    type: GarmentType.tee,
    tagline: '100% cashmere, ribbed trims, relaxed fit.',
    colors: [
      ('Grey', Color(0xFFA3A3A6)),
      ('Oat', Color(0xFFD8CDBC)),
      ('Black', Color(0xFF1F1F21)),
      ('Camel', Color(0xFFB8804A)),
    ],
  ),
  Product(
    slug: 'turtleneck',
    name: 'Cashmere Turtleneck',
    word: 'KNIT',
    category: 'Tops',
    price: 89.95,
    type: GarmentType.knitDress,
    tagline: 'Fine-gauge cashmere, folded neck.',
    colors: [
      ('Oat', Color(0xFFD8CDBC)),
      ('Grey', Color(0xFF8E8E92)),
      ('Black', Color(0xFF1F1F21)),
      ('Camel', Color(0xFFB8804A)),
    ],
  ),
  Product(
    slug: 'silk_shirt',
    name: 'Silk Shirt',
    word: 'SILK',
    category: 'Tops',
    price: 69.95,
    type: GarmentType.shirt,
    tagline: 'Fluid silk, concealed placket, soft collar.',
    colors: [
      ('Ivory', Color(0xFFF2EEE6)),
      ('Black', Color(0xFF1F1F21)),
      ('Champagne', Color(0xFFE5C99E)),
      ('Sky', Color(0xFFA9C3E0)),
    ],
  ),
  Product(
    slug: 'slip_dress',
    name: 'Satin Slip Dress',
    word: 'SLIP',
    category: 'Dresses',
    price: 49.95,
    type: GarmentType.slipDress,
    tagline: 'Bias-cut satin, thin straps, midi length.',
    bar: false,
    colors: [
      ('Taupe', Color(0xFF8C7A68)),
      ('Black', Color(0xFF1F1F21)),
      ('Champagne', Color(0xFFE5C99E)),
      ('Olive', Color(0xFF6E7A4A)),
    ],
  ),
  Product(
    slug: 'knit_dress',
    name: 'Ribbed Knit Dress',
    word: 'RIB',
    category: 'Dresses',
    price: 59.95,
    type: GarmentType.knitDress,
    tagline: 'Ribbed knit, high neck, close fit.',
    colors: [
      ('Black', Color(0xFF1F1F21)),
      ('Grey', Color(0xFF8E8E92)),
      ('Camel', Color(0xFFB8804A)),
      ('Oat', Color(0xFFD8CDBC)),
    ],
  ),
];

/// One line in the bag.
class BagLine {
  BagLine(this.index, this.colorIndex, this.size);

  final int index;
  final int colorIndex;
  final String size;
  var qty = 1;

  Product get product => catalog[index];
  (String, Color) get colour => product.colors[colorIndex];
  double get total => product.price * qty;
}

/// Bag lines and picked colour per product, shared by all screens.
class ShopState extends ChangeNotifier {
  final lines = <BagLine>[];
  final colorOf = List<int>.filled(catalog.length, 0);

  int get bag => lines.fold(0, (n, l) => n + l.qty);
  double get subtotal => lines.fold(0.0, (t, l) => t + l.total);
  double get shipping => lines.isEmpty || subtotal >= 150 ? 0 : 9.95;
  double get total => subtotal + shipping;

  Color color(int i) => catalog[i].colors[colorOf[i]].$2;

  void pick(int i, int c) {
    colorOf[i] = c;
    notifyListeners();
  }

  void add(int index, int colorIndex, String size) {
    for (final l in lines) {
      if (l.index == index && l.colorIndex == colorIndex && l.size == size) {
        l.qty++;
        notifyListeners();
        return;
      }
    }
    lines.add(BagLine(index, colorIndex, size));
    notifyListeners();
  }

  void setQty(BagLine line, int qty) {
    if (qty <= 0) {
      lines.remove(line);
    } else {
      line.qty = qty;
    }
    notifyListeners();
  }

  void clearBag() {
    lines.clear();
    notifyListeners();
  }

  void reset() {
    lines.clear();
    colorOf.fillRange(0, colorOf.length, 0);
    notifyListeners();
  }
}
