import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/cart_provider.dart';
import '../models/watch_model.dart';
import 'detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Favorites',
            style: GoogleFonts.playfairDisplay(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.white)),
      ),
      body: Consumer<FavoritesProvider>(
        builder: (context, favProv, _) {
          if (!favProv.isInitialized) {
            return const Center(child: CircularProgressIndicator());
          }
          if (favProv.favorites.isEmpty) return _buildEmpty();

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 12),
            itemCount: favProv.favorites.length,
            itemBuilder: (context, i) =>
                _buildItem(context, favProv.favorites[i], favProv),
          );
        },
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.favorite_border,
              size: 64, color: Colors.white.withOpacity(0.15)),
          const SizedBox(height: 16),
          Text('No favorites yet',
              style: GoogleFonts.playfairDisplay(
                  fontSize: 20,
                  color: Colors.white54,
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          const Text('Tap the heart on any watch to save it here',
              style: TextStyle(fontSize: 14, color: Colors.white38)),
          const SizedBox(height: 12),
          // Exercise 2 note
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 32),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A2E),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white12),
            ),
            child: const Text(
              'Your favorites are saved locally and will be here when you reopen the app.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.white38),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItem(
      BuildContext context, Watch watch, FavoritesProvider favProv) {
    final cartProv = context.read<CartProvider>();
    final inCart = context.watch<CartProvider>().isInCart(watch.id);

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DetailScreen(watch: watch)),
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: Row(
          children: [
            // Thumbnail
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                bottomLeft: Radius.circular(16),
              ),
              child: watch.thumbnail.isNotEmpty
                  ? Image.network(watch.thumbnail,
                      width: 100,
                      height: 110,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _fallback(watch))
                  : _fallback(watch),
            ),
            // Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(watch.brand,
                        style: const TextStyle(
                            fontSize: 11,
                            color: Colors.white54,
                            letterSpacing: 1)),
                    const SizedBox(height: 4),
                    Text(watch.title,
                        style: GoogleFonts.playfairDisplay(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 6),
                    Text(watch.priceFormatted,
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFD4AF37))),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 28,
                            child: inCart
                                ? OutlinedButton(
                                    onPressed: () =>
                                        cartProv.removeFromCart(watch.id),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: const Color(0xFFD4AF37),
                                      side: const BorderSide(
                                          color: Color(0xFFD4AF37), width: 1),
                                      padding: EdgeInsets.zero,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8)),
                                    ),
                                    child: const Text('In Cart',
                                        style: TextStyle(fontSize: 11)),
                                  )
                                : ElevatedButton(
                                    onPressed: () =>
                                        cartProv.addToCart(watch),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          const Color(0xFFD4AF37),
                                      foregroundColor: Colors.black,
                                      padding: EdgeInsets.zero,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8)),
                                    ),
                                    child: const Text('Add to Cart',
                                        style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600)),
                                  ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () =>
                              favProv.removeFromFavorites(watch.id),
                          child: const Icon(Icons.favorite,
                              color: Color(0xFFE53935), size: 22),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fallback(Watch watch) {
    return Container(
      width: 100,
      height: 110,
      color: const Color(0xFF2C2C3E),
      child: Center(
        child: Text(
          watch.brand.isNotEmpty ? watch.brand[0] : 'W',
          style: const TextStyle(
              color: Colors.white54,
              fontWeight: FontWeight.bold,
              fontSize: 22),
        ),
      ),
    );
  }
}
