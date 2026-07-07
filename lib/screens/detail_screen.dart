import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/watch_model.dart';
import '../providers/cart_provider.dart';
import '../providers/favorites_provider.dart';

class DetailScreen extends StatelessWidget {
  final Watch watch;
  const DetailScreen({super.key, required this.watch});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 24),
                  _buildSpecs(),
                  const SizedBox(height: 24),
                  _buildDescription(),
                  const SizedBox(height: 32),
                  _buildActions(context),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 280,
      pinned: true,
      backgroundColor: const Color(0xFF1A1A2E),
      leading: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: Colors.black38,
              borderRadius: BorderRadius.circular(10)),
          child: const Icon(Icons.arrow_back_ios_new,
              color: Colors.white, size: 18),
        ),
      ),
      actions: [
        Consumer<FavoritesProvider>(
          builder: (_, favProv, __) {
            final isFav = favProv.isFavorite(watch.id);
            return GestureDetector(
              onTap: () => favProv.toggleFavorite(watch),
              child: Container(
                margin: const EdgeInsets.all(8),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: Colors.black38,
                    borderRadius: BorderRadius.circular(10)),
                child: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav
                      ? const Color(0xFFE53935)
                      : Colors.white,
                  size: 20,
                ),
              ),
            );
          },
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: watch.thumbnail.isNotEmpty
            ? Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    watch.thumbnail,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _fallbackHero(),
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0xFF0F0F1A)],
                      ),
                    ),
                  ),
                ],
              )
            : _fallbackHero(),
      ),
    );
  }

  Widget _fallbackHero() {
    return Container(
      color: const Color(0xFF1A1A2E),
      child: Center(
        child: Text(
          watch.brand.isNotEmpty ? watch.brand[0] : 'W',
          style: GoogleFonts.playfairDisplay(
              fontSize: 72,
              fontWeight: FontWeight.bold,
              color: Colors.white24),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _chip(watch.brand, const Color(0xFF2C2C3E)),
            const SizedBox(width: 8),
            _chip(
              watch.genderLabel,
              watch.gender == WatchGender.men
                  ? const Color(0xFF1E3A5F)
                  : const Color(0xFF5F1E3A),
              textColor: watch.gender == WatchGender.men
                  ? const Color(0xFF7EB3F7)
                  : const Color(0xFFF7B3D0),
            ),
            if (watch.hasDiscount) ...[
              const SizedBox(width: 8),
              _chip('-${watch.discountPercent}% OFF',
                  const Color(0xFF5F1010),
                  textColor: const Color(0xFFE53935)),
            ],
          ],
        ),
        const SizedBox(height: 12),
        Text(watch.title,
            style: GoogleFonts.playfairDisplay(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                height: 1.2)),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(watch.priceFormatted,
                style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFD4AF37))),
            if (watch.hasDiscount) ...[
              const SizedBox(width: 10),
              Text('\$${watch.originalPrice.toStringAsFixed(2)}',
                  style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white38,
                      decoration: TextDecoration.lineThrough)),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(Icons.star, color: const Color(0xFFD4AF37), size: 16),
            const SizedBox(width: 4),
            Text('${watch.rating}',
                style: const TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(width: 16),
            Icon(Icons.inventory_2_outlined,
                color: watch.stock > 0
                    ? const Color(0xFF90C290)
                    : const Color(0xFFE53935),
                size: 16),
            const SizedBox(width: 4),
            Text(
              watch.stock > 0 ? '${watch.stock} in stock' : 'Out of stock',
              style: TextStyle(
                  color: watch.stock > 0
                      ? const Color(0xFF90C290)
                      : const Color(0xFFE53935),
                  fontSize: 13),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSpecs() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('SPECIFICATIONS',
              style: TextStyle(
                  fontSize: 11,
                  color: Color(0xFFD4AF37),
                  letterSpacing: 2,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 14),
          _specRow(Icons.label_outline, 'Brand', watch.brand),
          _divider(),
          _specRow(Icons.person_outline, 'Collection', watch.genderLabel),
          _divider(),
          _specRow(Icons.star_outline, 'Rating', '${watch.rating} / 5.0'),
          _divider(),
          _specRow(Icons.inventory_2_outlined, 'Stock', '${watch.stock} units'),
          _divider(),
          _specRow(Icons.local_offer_outlined, 'Discount',
              watch.hasDiscount ? '${watch.discountPercent}% off' : 'No discount'),
        ],
      ),
    );
  }

  Widget _specRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.white38, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label,
                style: const TextStyle(fontSize: 13, color: Colors.white54)),
          ),
          Text(value,
              style: const TextStyle(
                  fontSize: 13,
                  color: Colors.white,
                  fontWeight: FontWeight.w500),
              textAlign: TextAlign.right),
        ],
      ),
    );
  }

  Widget _divider() =>
      Divider(color: Colors.white.withOpacity(0.06), height: 1);

  Widget _buildDescription() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('DESCRIPTION',
            style: TextStyle(
                fontSize: 11,
                color: Color(0xFFD4AF37),
                letterSpacing: 2,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        Text(watch.description,
            style: const TextStyle(
                fontSize: 14, color: Colors.white70, height: 1.7)),
      ],
    );
  }

  Widget _buildActions(BuildContext context) {
    return Consumer2<CartProvider, FavoritesProvider>(
      builder: (context, cartProv, favProv, _) {
        final inCart = cartProv.isInCart(watch.id);
        final isFav = favProv.isFavorite(watch.id);
        return Column(
          children: [
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () {
                  if (inCart) {
                    cartProv.removeFromCart(watch.id);
                  } else {
                    cartProv.addToCart(watch);
                  }
                },
                icon: Icon(
                  inCart
                      ? Icons.remove_shopping_cart_outlined
                      : Icons.shopping_cart_outlined,
                  size: 20,
                ),
                label: Text(
                  inCart ? 'Remove from Cart' : 'Add to Cart',
                  style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      inCart ? const Color(0xFF2C2C3E) : const Color(0xFFD4AF37),
                  foregroundColor: inCart ? Colors.white70 : Colors.black,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () => favProv.toggleFavorite(watch),
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  size: 20,
                  color: isFav ? const Color(0xFFE53935) : Colors.white54,
                ),
                label: Text(
                  isFav ? 'Remove from Favorites' : 'Add to Favorites',
                  style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.5),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor:
                      isFav ? const Color(0xFFE53935) : Colors.white70,
                  side: BorderSide(
                    color: isFav
                        ? const Color(0xFFE53935).withOpacity(0.5)
                        : Colors.white24,
                  ),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _chip(String label, Color bg, {Color textColor = Colors.white70}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg.withOpacity(0.3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: bg, width: 1),
      ),
      child: Text(label,
          style: TextStyle(
              fontSize: 11, color: textColor, letterSpacing: 1.5)),
    );
  }
}
