import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/watch_model.dart';
import '../providers/product_provider.dart';
import '../widgets/watch_card.dart';
import 'detail_screen.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  static const _categories = [
    _CategoryMeta(label: 'Men', icon: Icons.man_outlined,
        color: Color(0xFF1E3A5F), accent: Color(0xFF7EB3F7)),
    _CategoryMeta(label: 'Women', icon: Icons.woman_outlined,
        color: Color(0xFF5F1E3A), accent: Color(0xFFF7B3D0)),
    _CategoryMeta(label: 'Luxury', icon: Icons.diamond_outlined,
        color: Color(0xFF3E3E1E), accent: Color(0xFFD4AF37)),
    _CategoryMeta(label: 'Best Rating', icon: Icons.star_outline,
        color: Color(0xFF2C3E2C), accent: Color(0xFF90C290)),
    _CategoryMeta(label: 'On Sale', icon: Icons.local_offer_outlined,
        color: Color(0xFF3E1E1E), accent: Color(0xFFE53935)),
    _CategoryMeta(label: 'In Stock', icon: Icons.inventory_2_outlined,
        color: Color(0xFF1E2C3E), accent: Color(0xFF61C4F4)),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Categories',
            style: GoogleFonts.playfairDisplay(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.white)),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: 1.2,
        ),
        itemCount: _categories.length,
        itemBuilder: (context, i) => _CategoryCard(
          meta: _categories[i],
          onTap: () => _openCategory(context, _categories[i]),
        ),
      ),
    );
  }

  void _openCategory(BuildContext context, _CategoryMeta meta) {
    final allWatches = context.read<ProductProvider>().products;
    final filtered = _filter(meta.label, allWatches);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _CategoryPage(meta: meta, watches: filtered),
      ),
    );
  }

  List<Watch> _filter(String label, List<Watch> all) {
    switch (label) {
      case 'Men':
        return all.where((w) => w.gender == WatchGender.men).toList();
      case 'Women':
        return all.where((w) => w.gender == WatchGender.women).toList();
      case 'Luxury':
        return all.where((w) => w.price > 500).toList();
      case 'Best Rating':
        final sorted = [...all]..sort((a, b) => b.rating.compareTo(a.rating));
        return sorted.take(6).toList();
      case 'On Sale':
        return all.where((w) => w.hasDiscount).toList();
      case 'In Stock':
        return all.where((w) => w.stock > 0).toList();
      default:
        return all;
    }
  }
}

class _CategoryCard extends StatelessWidget {
  final _CategoryMeta meta;
  final VoidCallback onTap;
  const _CategoryCard({required this.meta, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: meta.color,
          borderRadius: BorderRadius.circular(18),
          border:
              Border.all(color: meta.accent.withOpacity(0.3), width: 1),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 4))
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: meta.accent.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(meta.icon, color: meta.accent, size: 28),
            ),
            const SizedBox(height: 10),
            Text(meta.label,
                style: TextStyle(
                    color: meta.accent,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5)),
          ],
        ),
      ),
    );
  }
}

class _CategoryPage extends StatelessWidget {
  final _CategoryMeta meta;
  final List<Watch> watches;
  const _CategoryPage({required this.meta, required this.watches});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(meta.label,
            style: GoogleFonts.playfairDisplay(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.white)),
      ),
      body: watches.isEmpty
          ? Center(
              child: Text('No watches in this category',
                  style: TextStyle(color: Colors.white38, fontSize: 16)))
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 12),
              itemCount: watches.length,
              itemBuilder: (_, i) => WatchCard(
                watch: watches[i],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => DetailScreen(watch: watches[i])),
                ),
              ),
            ),
    );
  }
}

class _CategoryMeta {
  final String label;
  final IconData icon;
  final Color color;
  final Color accent;
  const _CategoryMeta(
      {required this.label,
      required this.icon,
      required this.color,
      required this.accent});
}
