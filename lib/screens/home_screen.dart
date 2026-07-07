import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/watch_model.dart';
import '../providers/product_provider.dart';
import '../widgets/watch_card.dart';
import '../widgets/loading_shimmer.dart';
import '../widgets/offline_banner.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    // Trigger API fetch on first build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().loadProducts();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text('Watch',
                style: GoogleFonts.playfairDisplay(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.white)),
            Text(' Haven',
                style: GoogleFonts.playfairDisplay(
                    fontSize: 22,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFFD4AF37),
                    fontStyle: FontStyle.italic)),
          ],
        ),
        actions: [
          Consumer<ProductProvider>(
            builder: (_, prodProv, __) => prodProv.isOfflineMode
                ? const SizedBox.shrink()
                : IconButton(
                    icon: const Icon(Icons.refresh, color: Colors.white54),
                    onPressed: () => prodProv.loadProducts(),
                    tooltip: 'Refresh',
                  ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFFD4AF37),
          indicatorWeight: 2,
          labelColor: const Color(0xFFD4AF37),
          unselectedLabelColor: Colors.white54,
          labelStyle: const TextStyle(
              fontWeight: FontWeight.w600, fontSize: 13, letterSpacing: 0.5),
          unselectedLabelStyle:
              const TextStyle(fontWeight: FontWeight.w400, fontSize: 13),
          tabs: const [
            Tab(text: 'ALL'),
            Tab(text: 'MEN'),
            Tab(text: 'WOMEN'),
          ],
        ),
      ),
      body: Consumer<ProductProvider>(
        builder: (context, prodProv, _) {
          return Column(
            children: [
              // Offline banner (Exercise 3)
              if (prodProv.isOfflineMode)
                OfflineBanner(lastFetchTime: prodProv.lastFetchTime),

              Expanded(child: _buildBody(prodProv)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBody(ProductProvider prodProv) {
    // Loading state — show shimmer (Exercise 1)
    if (prodProv.isLoading) {
      return const LoadingShimmer();
    }

    // Error state — no data and no cache
    if (prodProv.hasError) {
      return _buildError(prodProv);
    }

    // Success — show tabbed lists
    return TabBarView(
      controller: _tabController,
      children: [
        _buildList(prodProv.products),
        _buildList(prodProv.menWatches),
        _buildList(prodProv.womenWatches),
      ],
    );
  }

  Widget _buildError(ProductProvider prodProv) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_off_outlined,
                size: 64, color: Colors.white.withOpacity(0.15)),
            const SizedBox(height: 16),
            Text('No Connection',
                style: GoogleFonts.playfairDisplay(
                    fontSize: 20,
                    color: Colors.white54,
                    fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            Text(
              prodProv.errorMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Colors.white38),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => prodProv.retry(),
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD4AF37),
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(List<Watch> watches) {
    if (watches.isEmpty) {
      return const Center(
        child: Text('No watches found',
            style: TextStyle(color: Colors.white38, fontSize: 16)),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: watches.length,
      itemBuilder: (_, i) => WatchCard(
        watch: watches[i],
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DetailScreen(watch: watches[i])),
        ),
      ),
    );
  }
}
