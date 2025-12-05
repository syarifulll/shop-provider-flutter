import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

// ==================================================
// MODEL PRODUCT
// ==================================================
class Product {
  final String name;
  final int price;
  Product(this.name, this.price);
}

// ==================================================
// PROVIDER CART
// ==================================================
class CartProvider extends ChangeNotifier {
  final Map<Product, int> _cartItems = {};
  bool cartAnimation = false;

  Map<Product, int> get cartItems => _cartItems;

  void addToCart(Product product, {int quantity = 1}) {
    _cartItems.update(
      product,
      (value) => value + quantity,
      ifAbsent: () => quantity,
    );
    _triggerCartAnimation();
    notifyListeners();
  }

  void addToCartWithQuantity(Product product, int quantityChange) {
    if (_cartItems.containsKey(product)) {
      int newQty = _cartItems[product]! + quantityChange;
      if (newQty <= 0) {
        _cartItems.remove(product);
      } else {
        _cartItems[product] = newQty;
      }
      notifyListeners();
    }
  }

  void removeFromCart(Product product) {
    _cartItems.remove(product);
    notifyListeners();
  }

  void _triggerCartAnimation() {
    cartAnimation = true;
    notifyListeners();
    Future.delayed(const Duration(milliseconds: 300), () {
      cartAnimation = false;
      notifyListeners();
    });
  }

  int totalItems() => _cartItems.values.fold(0, (sum, val) => sum + val);
}

// ==================================================
// MAIN APP
// ==================================================
void main() {
  runApp(
    ChangeNotifierProvider(create: (_) => CartProvider(), child: const MyApp()),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isDark = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        brightness: Brightness.light,
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.blueGrey[50],
        cardColor: Colors.white,
        dividerColor: Colors.grey[300],
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.grey[900],
        cardColor: Colors.grey[800],
        dividerColor: Colors.white24,
      ),
      home: ProductListScreen(
        onToggleTheme: () => setState(() => _isDark = !_isDark),
      ),
    );
  }
}

// ==================================================
// PRODUCT LIST SCREEN (FIXED, NO OVERFLOW)
// ==================================================
class ProductListScreen extends StatelessWidget {
  final VoidCallback onToggleTheme;
  ProductListScreen({super.key, required this.onToggleTheme});

  final List<Product> products = [
    Product("Apel Merah", 10000),
    Product("Pisang Ambon", 8000),
    Product("Jeruk Bali", 12000),
    Product("Mangga Manalagi", 15000),
    Product("Strawberry", 25000),
  ];

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final formatRupiah = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ');

    return Scaffold(
      appBar: AppBar(
        title: const Text("Daftar Produk"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.dark_mode),
            onPressed: onToggleTheme,
          ),
          Stack(
            children: [
              IconButton(
                icon: Icon(
                  cart.cartAnimation
                      ? Icons.shopping_cart_rounded
                      : Icons.shopping_cart_outlined,
                ),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CartScreen()),
                ),
              ),
              if (cart.totalItems() > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.redAccent.withOpacity(0.7),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: Text(
                      cart.totalItems().toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView.builder(
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
            int qty = 1;

            return StatefulBuilder(
              builder: (context, setStateQty) {
                // Bagian nama & harga
                final namePriceSection = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatRupiah.format(product.price),
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                );

                // Bagian tombol qty
                final qtySection = Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      iconSize: 28,
                      onPressed: qty > 1
                          ? () => setStateQty(() => qty--)
                          : null,
                    ),
                    SizedBox(
                      width: 32,
                      child: Text(
                        qty.toString(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      iconSize: 28,
                      onPressed: () => setStateQty(() => qty++),
                    ),
                  ],
                );

                // Tombol tambah keranjang
                final addButton = SizedBox(
                  height: 36,
                  child: ElevatedButton(
                    onPressed: () => cart.addToCart(product, quantity: qty),
                    child: const FittedBox(
                      child: Text(
                        "Masukkan ke Keranjang",
                        style: TextStyle(fontSize: 14),
                      ),
                    ),
                  ),
                );

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Theme.of(
                              context,
                            ).dividerColor.withOpacity(0.2),
                          ),
                        ),

                        // RESPONSIVE FIX
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            bool isSmall = constraints.maxWidth < 360;

                            return isSmall
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      namePriceSection,
                                      const SizedBox(height: 12),

                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          qtySection,
                                          Expanded(child: addButton),
                                        ],
                                      ),
                                    ],
                                  )
                                : Row(
                                    children: [
                                      Expanded(
                                        flex: 3,
                                        child: namePriceSection,
                                      ),
                                      Expanded(flex: 2, child: qtySection),
                                      Expanded(flex: 3, child: addButton),
                                    ],
                                  );
                          },
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

// ==================================================
// CART SCREEN
// ==================================================
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final formatRupiah = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ');

    int totalPrice = 0;
    cart.cartItems.forEach((p, qty) => totalPrice += p.price * qty);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Keranjang"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: cart.cartItems.isEmpty
            ? const Center(child: Text("Keranjang kosong 😔"))
            : Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      itemCount: cart.cartItems.length,
                      itemBuilder: (context, index) {
                        final product = cart.cartItems.keys.elementAt(index);
                        final qty = cart.cartItems[product]!;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Theme.of(
                                    context,
                                  ).cardColor.withOpacity(0.3),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: Theme.of(
                                      context,
                                    ).dividerColor.withOpacity(0.2),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          product.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          formatRupiah.format(product.price),
                                          style: const TextStyle(fontSize: 16),
                                        ),
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                            Icons.remove_circle_outline,
                                          ),
                                          onPressed: qty > 1
                                              ? () =>
                                                    cart.addToCartWithQuantity(
                                                      product,
                                                      -1,
                                                    )
                                              : null,
                                        ),
                                        Text(
                                          qty.toString(),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.add_circle_outline,
                                          ),
                                          onPressed: () =>
                                              cart.addToCartWithQuantity(
                                                product,
                                                1,
                                              ),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete),
                                          onPressed: () =>
                                              cart.removeFromCart(product),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Theme.of(
                              context,
                            ).dividerColor.withOpacity(0.2),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Total",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ),
                            Text(
                              formatRupiah.format(totalPrice),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Checkout berhasil!")),
                      );
                      cart.cartItems.clear();
                      cart.notifyListeners();
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                    ),
                    child: const Text(
                      "Checkout",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
