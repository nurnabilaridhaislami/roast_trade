import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/product_provider.dart';
import 'product_detail_screen.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final userId = context.read<AuthProvider>().currentUser?.id;
      if (userId != null) context.read<ProductProvider>().loadFavorites(userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();
    final favorites = provider.favoriteProducts;
    return Scaffold(
      appBar: AppBar(title: const Text('Produk Favorit')),
      body: favorites.isEmpty
          ? const Center(child: Text('Belum ada produk favorit.'))
          : ListView.builder(
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final product = favorites[index];
                return ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.local_cafe_outlined),
                  ),
                  title: Text(product.name),
                  subtitle: Text(
                    '${product.origin} • Rp${product.discountedPrice}',
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ProductDetailScreen(product: product),
                    ),
                  ),
                  trailing: IconButton(
                    tooltip: 'Hapus dari favorit',
                    icon: const Icon(Icons.favorite, color: Colors.red),
                    onPressed: () async {
                      final userId = context
                          .read<AuthProvider>()
                          .currentUser
                          ?.id;
                      final productId = product.id;
                      if (userId == null || productId == null) return;
                      try {
                        await context
                            .read<ProductProvider>()
                            .toggleFavorite(userId, productId);
                      } catch (error) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              error.toString().replaceFirst('Exception: ', ''),
                            ),
                          ),
                        );
                      }
                    },
                  ),
                );
              },
            ),
    );
  }
}
