import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/watch_model.dart';
import '../providers/cart_provider.dart';
import '../providers/favorites_provider.dart';

class WatchCard extends StatelessWidget {
  final Watch watch;
  final VoidCallback onTap;

  const WatchCard({super.key, required this.watch, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Consumer2<FavoritesProvider, CartProvider>(
      builder: (context, favProv, cartProv, _) {
        final isFav = favProv.isFavorite(watch.id);
        final inCart = cartProv.isInCart(watch.id);

        return GestureDetector(
          onTap: onTap,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A2E),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                _buildImage(),
                Expanded(
                    child: _buildInfo(context, isFav, inCart, favProv, cartProv)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildImage() {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            bottomLeft: Radius.circular(16),
          ),
          child: watch.thumbnail.isNotEmpty
              ? Image.network(
                  watch.thumbnail,
                  width: 110,
                  height: 120,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _fallbackImage(),
                  loadingBuilder: (_, child, progress) {
                    if (progress == null) return child;
                    return _fallbackImage();
                  },
                )
              : _fallbackImage(),
        ),
        if (watch.hasDiscount)
          Positioned(
            top: 8,
            left: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFE53935),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '-${watch.discountPercent}%',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold),
              ),
            ),
          ),
      ],
    );
  }

  Widget _fallbackImage() {
    return Container(
      width: 110,
      height: 120,
      color: const Color(0xFF2C2C3E),
      child: Center(
        child: Text(
          watch.brand.isNotEmpty ? watch.brand[0] : 'W',
          style: GoogleFonts.playfairDisplay(
              fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white54),
        ),
      ),
    );
  }

  Widget _buildInfo(BuildContext context, bool isFav, bool inCart,
      FavoritesProvider favProv, CartProvider cartProv) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _chip(
                watch.brand,
                const Color(0xFF2C2C3E),
              ),
              const SizedBox(width: 6),
              _chip(
                watch.genderLabel,
                watch.gender == WatchGender.men
                    ? const Color(0xFF1E3A5F)
                    : const Color(0xFF5F1E3A),
                textColor: watch.gender == WatchGender.men
                    ? const Color(0xFF7EB3F7)
                    : const Color(0xFFF7B3D0),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            watch.title,
            style: GoogleFonts.playfairDisplay(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                watch.priceFormatted,
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFD4AF37)),
              ),
              if (watch.hasDiscount) ...[
                const SizedBox(width: 6),
                Text(
                  '\$${watch.originalPrice.toStringAsFixed(0)}',
                  style: const TextStyle(
                      fontSize: 11,
                      color: Colors.white38,
                      decoration: TextDecoration.lineThrough),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              GestureDetector(
                onTap: () => favProv.toggleFavorite(watch),
                child: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? const Color(0xFFE53935) : Colors.white38,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 30,
                  child: inCart
                      ? OutlinedButton(
                          onPressed: () => cartProv.removeFromCart(watch.id),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFD4AF37),
                            side: const BorderSide(
                                color: Color(0xFFD4AF37), width: 1),
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text('In Cart',
                              style: TextStyle(fontSize: 12)),
                        )
                      : ElevatedButton(
                          onPressed: () => cartProv.addToCart(watch),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD4AF37),
                            foregroundColor: Colors.black,
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text('Add to Cart',
                              style: TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w600)),
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, Color bg, {Color textColor = Colors.white70}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: bg.withOpacity(0.4),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: bg, width: 1),
      ),
      child: Text(label,
          style: TextStyle(fontSize: 9, color: textColor, letterSpacing: 0.3)),
    );
  }
}
