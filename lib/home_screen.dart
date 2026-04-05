import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'auth_provider.dart';
import 'cart_provider.dart';
import 'product_service.dart';
import 'product.dart';
import 'product_card.dart';
import 'cart_service.dart';
import 'cart_item.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Product>> _productsFuture;
  final ProductService _productService = ProductService();
  String _searchTerm = '';
  String _selectedCategory = 'الكل';
  String _sortOption = 'افتراضي';
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _productsFuture = _productService.getProducts();
    context.read<CartProvider>().loadFavorites();
  }

  void _updateProducts() {
    setState(() {
      _productsFuture = _productService.getProducts(
        search: _searchTerm,
        category: _selectedCategory,
        sort: _sortOption,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Clean Shop'),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () => Navigator.pushNamed(context, '/cart'),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Color(0xFF22C55E)),
              child: Text(
                'Clean Shop',
                style: Theme.of(context).textTheme.headlineSmall!.copyWith(color: Colors.white),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('الرئيسية'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.shopping_cart),
              title: const Text('السلة'),
              onTap: () => Navigator.pushNamed(context, '/cart'),
            ),
            ListTile(
              leading: const Icon(Icons.list),
              title: const Text('الطلبات'),
              onTap: () => Navigator.pushNamed(context, '/order_confirmation'),
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('تسجيل الخروج'),
              onTap: () {
                context.read<AuthProvider>().logout();
                Navigator.pushReplacementNamed(context, '/login');
              },
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'ابحث عن منتج',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              //textDirection: TextDirection.rtl,
              onChanged: (value) {
                _searchTerm = value;
                _updateProducts();
              },
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                'الكل',
                'القسم 1',
                'القسم 2',
                'القسم 3'
              ].map((category) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: ChoiceChip(
                  label: Text(category),
                  selected: _selectedCategory == category,
                  onSelected: (selected) {
                    if (selected) {
                      _selectedCategory = category;
                      _updateProducts();
                    }
                  },
                ),
              )).toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DropdownButton<String>(
              value: _sortOption,
              items: ['افتراضي', 'أبجدي', 'السعر'].map((option) {
                return DropdownMenuItem(value: option, child: Text(option));
              }).toList(),
              onChanged: (value) {
                _sortOption = value!;
                _updateProducts();
              },
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Product>>(
              future: _productsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('خطأ: ${snapshot.error}'));
                }
                final products = snapshot.data ?? [];
                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.75,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return ProductCard(
                      product: product,
                      onAddToCart: () async {
                        final authProvider = context.read<AuthProvider>();
                        if (authProvider.token == null) return;
                        try {
                          await CartService().addToCart(
                            token: authProvider.token!,
                            productId: product.id,
                          );
                          context.read<CartProvider>().addToCart(CartItem(id: product.id, product: product, quantity: 1));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('تم إضافة ${product.name} إلى السلة')),
                          );
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
                        }
                      },
                      onFavorite: () => context.read<CartProvider>().toggleFavorite(product.id),
                      isFavorite: context.watch<CartProvider>().favorites.contains(product.id),
                      onTap: () => Navigator.pushNamed(context, '/product_detail', arguments: product.id),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}