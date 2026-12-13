import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product_model.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/product_provider.dart';
import '../widgets/product_image.dart';
import '../widgets/roast_trade_logo.dart';
import '../widgets/status_badges.dart';
import 'cart_screen.dart';
import 'product_detail_screen.dart';
import 'profile_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  static const _coffee = Color(0xFF2B1610);
  static const _amber = Color(0xFFD98A29);
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ProductProvider>().loadProducts();
      final userId = context.read<AuthProvider>().currentUser?.id;
      if (userId != null) {
        context.read<CartProvider>().loadCart(userId);
        context.read<ProductProvider>().loadFavorites(userId);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductProvider>();
    final cartCount = context.watch<CartProvider>().totalItems;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        Row(
                          children: [
                            const RoastTradeLogo(size: 32),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                'Beranda / Katalog',
                                style: TextStyle(
                                  fontSize: 23,
                                  fontWeight: FontWeight.w800,
                                  color: _coffee,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () =>
                                  FocusScope.of(context)
                                      .requestFocus(_searchFocusNode),
                              icon: const Icon(
                                Icons.search,
                                size: 28,
                                color: _coffee,
                              ),
                            ),
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                IconButton(
                                  onPressed: () =>
                                      _openScreen(const CartScreen()),
                                  icon: const Icon(
                                    Icons.shopping_cart_outlined,
                                    size: 27,
                                    color: _coffee,
                                  ),
                                ),
                                if (cartCount > 0)
                                  Positioned(
                                    right: 1,
                                    top: 0,
                                    child: CircleAvatar(
                                      radius: 10,
                                      backgroundColor: _amber,
                                      child: Text(
                                        '$cartCount',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          focusNode: _searchFocusNode,
                          controller: _searchController,
                          onChanged: products.searchProducts,
                          decoration: InputDecoration(
                            hintText: 'Cari biji kopi...',
                            prefixIcon: const Icon(
                              Icons.search,
                              color: Colors.black54,
                            ),
                            suffixIcon: IconButton(
                              tooltip: 'Hapus pencarian',
                              onPressed: () {
                                _searchController.clear();
                                products.searchProducts('');
                              },
                              icon: const Icon(Icons.tune, color: _coffee),
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF2F2F2),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        _PromoCard(
                          onTap: () => products.filterByCategory('Semua'),
                        ),
                        const SizedBox(height: 22),
                        const Text(
                          'Kategori',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 42,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children:
                                [
                                  ('Semua', 'Semua'),
                                  ('Arabika', 'Arabica'),
                                  ('Robusta', 'Robusta'),
                                  ('Single Origin', 'Arabica'),
                                  ('Blend', 'House Blend'),
                                ].map((entry) {
                                  final active =
                                      products.selectedCategory == entry.$2;
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 9),
                                    child: ChoiceChip(
                                      label: Text(entry.$1),
                                      selected: active,
                                      onSelected: (_) =>
                                          products.filterByCategory(entry.$2),
                                      selectedColor: const Color(0xFFF5E8D9),
                                      backgroundColor: Colors.white,
                                      side: const BorderSide(
                                        color: Color(0xFFE3D6CC),
                                      ),
                                      labelStyle: TextStyle(
                                        color: active
                                            ? _coffee
                                            : Colors.black87,
                                        fontWeight: active
                                            ? FontWeight.w600
                                            : FontWeight.normal,
                                      ),
                                    ),
                                  );
                                }).toList(),
                          ),
                        ),
                        const SizedBox(height: 22),
                        const Text(
                          'Rekomendasi Terbaik',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 13),
                      ]),
                    ),
                  ),
                  if (products.isLoading)
                    const SliverFillRemaining(
                      child: Center(
                        child: CircularProgressIndicator(color: _amber),
                      ),
                    )
                  else if (products.errorMessage != null)
                    SliverFillRemaining(
                      child: Center(child: Text(products.errorMessage!)),
                    )
                  else if (products.products.isEmpty)
                    const SliverFillRemaining(
                      child: Center(child: Text('Produk tidak ditemukan.')),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      sliver: SliverGrid.builder(
                        itemCount: products.products.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 14,
                              childAspectRatio: .68,
                            ),
                        itemBuilder: (context, index) => _ProductCard(
                          product: products.products[index],
                          onTap: () async {
                            await Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => ProductDetailScreen(
                                  product: products.products[index],
                                ),
                              ),
                            );
                            if (context.mounted) {
                              context.read<ProductProvider>().loadProducts();
                            }
                          },
                        ),
                      ),
                    ),
                ],
              ),
            ),
            NavigationBar(
              selectedIndex: _selectedTab,
              onDestinationSelected: (index) {
                setState(() => _selectedTab = index);
                if (index == 1) {
                  FocusScope.of(context).requestFocus(_searchFocusNode);
                } else if (index == 2) {
                  _openScreen(const CartScreen());
                } else if (index == 3) {
                  _openScreen(const ProfileScreen());
                }
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Beranda',
                ),
                NavigationDestination(
                  icon: Icon(Icons.search),
                  label: 'Katalog',
                ),
                NavigationDestination(
                  icon: Icon(Icons.shopping_cart_outlined),
                  label: 'Keranjang',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  label: 'Profil',
                ),
              ],
              indicatorColor: const Color(0xFFFFE8C8),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openScreen(Widget screen) async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => screen));
    if (!mounted) return;
    setState(() => _selectedTab = 0);
    context.read<ProductProvider>().loadProducts();
  }
}

class _PromoCard extends StatelessWidget {
  const _PromoCard({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(20),
    child: Container(
      height: 175,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF341A10), Color(0xFF85502F)],
        ),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Special Promo\nCoffee Beans',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    height: 1.2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 16),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: Color(0xFFD98A29),
                    borderRadius: BorderRadius.all(Radius.circular(24)),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                    child: Text(
                      'Order Now',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const RoastTradeLogo(size: 68),
        ],
      ),
    ),
  );
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product, required this.onTap});
  final ProductModel product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isOutOfStock = product.stock <= 0;
    final price = product.discountedPrice.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => '.',
    );
    return Material(
      color: const Color(0xFFFAF4EE),
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isOutOfStock
                  ? Colors.red.shade300
                  : const Color(0xFFE7D9CE),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ProductImage(
                      imageUrl: product.imageUrl,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      backgroundColor: const Color(0xFFF3E8DD),
                    ),
                    if (isOutOfStock)
                      Positioned.fill(
                        child: ColoredBox(
                          color: Colors.black.withValues(alpha: 0.28),
                        ),
                      ),
                    if (isOutOfStock)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: StockStatusBadge(
                          stock: product.stock,
                          isStaff: false,
                        ),
                      ),
                    if (product.discountPercent > 0)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.redAccent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${product.discountPercent}% OFF',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(11, 9, 11, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF24140F),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(
                          Icons.star,
                          size: 17,
                          color: Color(0xFFD98A29),
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            product.roastLevel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Rp $price / ${product.weightGram}g',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          constraints: const BoxConstraints.tightFor(
                            width: 30,
                            height: 30,
                          ),
                          padding: EdgeInsets.zero,
                          tooltip: isOutOfStock
                              ? 'Stok Habis'
                              : 'Tambah ke keranjang',
                          onPressed: isOutOfStock
                              ? null
                              : () async {
                                  try {
                                    await context
                                        .read<CartProvider>()
                                        .addToCart(product);
                                  } catch (error) {
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          error.toString().replaceFirst(
                                            'Exception: ',
                                            '',
                                          ),
                                        ),
                                      ),
                                    );
                                    return;
                                  }
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        '${product.name} ditambahkan ke keranjang',
                                      ),
                                    ),
                                  );
                                },
                          icon: Icon(
                            Icons.add_circle,
                            color: isOutOfStock
                                ? Colors.grey.shade400
                                : const Color(0xFFD98A29),
                            size: 25,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
