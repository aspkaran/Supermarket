
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const SupermarketApp());
}

// Product model
class Product {
  final int id;
  final String name;
  final double price;
  final String image;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.image,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['title'],
      price: (json['price'] as num).toDouble(),
      image: json['image'],
    );
  }
}

class SupermarketApp extends StatelessWidget {
  const SupermarketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ASP Supermarket Shopping',
      theme: ThemeData(
        colorSchemeSeed: Colors.green,
        useMaterial3: true,
      ),
      home: const ShoppingHome(),
    );
  }
}

class ShoppingHome extends StatefulWidget {
  const ShoppingHome({super.key});

  @override
  State<ShoppingHome> createState() => _ShoppingHomeState();
}

class _ShoppingHomeState extends State<ShoppingHome> {

  // LIST: Store all products
  List<Product> products = [];

  // SET: Store unique product IDs
  Set<int> selectedProducts = {};

  // MAP: Store product ID and quantity
  Map<int, int> cart = {};

  bool loading = false;

  String error = '';

  // API call
  Future<void> fetchProducts() async {
    setState(() {
      loading = true;
      error = '';
    });

    try {
      final response = await http.get(
        Uri.parse('https://fakestoreapi.com/products'),
      );

      if (response.statusCode == 200) {
        List data = jsonDecode(response.body);

        setState(() {
          products = data
              .map((item) => Product.fromJson(item))
              .toList();
        });
      } else {
        throw Exception('API failed');
      }
    } catch (e) {
      setState(() {
        error = e.toString();
      });
    } finally {
      setState(() {
        loading = false;
      });
    }
  }

  // Add product to cart
  void addToCart(Product product) {
    setState(() {
      cart[product.id] = (cart[product.id] ?? 0) + 1;
      selectedProducts.add(product.id);
    });
  }

  // Remove product from cart
  void removeFromCart(Product product) {
    setState(() {
      if (cart.containsKey(product.id)) {
        cart[product.id] = cart[product.id]! - 1;

        if (cart[product.id] == 0) {
          cart.remove(product.id);
          selectedProducts.remove(product.id);
        }
      }
    });
  }

  // Find highest-priced product
  Product? get highestPricedProduct {
    if (products.isEmpty) return null;

    return products.reduce(
      (a, b) => a.price*93 > b.price*93 ? a : b,
    );
  }

  // Calculate cart total
  double get totalAmount {
    double total = 0;

    for (var product in products) {
      total += product.price *93*
          (cart[product.id] ?? 0);
    }

    return total;
  }

  // Calculate total cart quantity
  int get totalItems {
    return cart.values.fold(
      0,
      (sum, quantity) => sum + quantity,
    );
  }

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  @override
  Widget build(BuildContext context) {
    final highest = highestPricedProduct;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ASP Supermarket Shopping'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Badge(
              label: Text('$totalItems'),
              child: const Icon(Icons.shopping_cart),
            ),
            onPressed: showCart,
          ),
        ],
      ),

      body: loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : error.isNotEmpty
              ? Center(
                  child: Text(
                    'API Error: $error',
                  ),
                )
              : Column(
                  children: [

                    // Highest priced product
                    if (highest != null)
                      Card(
                        margin: const EdgeInsets.all(10),
                        color: Colors.orange.shade50,
                        child: ListTile(
                          leading: const Icon(
                            Icons.workspace_premium,
                            color: Colors.orange,
                            size: 35,
                          ),
                          title: const Text(
                            'Highest-Priced Product',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(highest.name),
                          trailing: Text(
                            '\₹${(highest.price * 93).toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.green,
                            ),
                          ),
                        ),
                      ),

                    Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.all(10),
                        itemCount: products.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.68,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),

                        itemBuilder: (context, index) {
                          final product = products[index];

                          final quantity =
                              cart[product.id] ?? 0;

                          return Card(
                            elevation: 3,
                            child: Padding(
                              padding: const EdgeInsets.all(8),

                              child: Column(
                                children: [
                                  Expanded(
                                    child: Image.network(
                                      product.image,
                                      fit: BoxFit.contain,
                                      errorBuilder:
                                          (_, __, ___) =>
                                              const Icon(
                                        Icons.shopping_bag,
                                        size: 50,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 5),

                                  Text(
                                    product.name,
                                    maxLines: 2,
                                    overflow:
                                        TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  ),

                                  Text(
                                    '\₹${(product.price * 93).toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      color: Colors.green,
                                      fontSize: 17,
                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  ),

                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.center,
                                    children: [
                                      IconButton(
                                        onPressed: quantity > 0
                                            ? () => removeFromCart(
                                                product)
                                            : null,
                                        icon: const Icon(
                                          Icons.remove_circle,
                                        ),
                                      ),

                                      Text('$quantity'),

                                      IconButton(
                                        onPressed: () =>
                                            addToCart(product),
                                        icon: const Icon(
                                          Icons.add_circle,
                                          color: Colors.green,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),

      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(15),
        color: Colors.green.shade50,

        child: Row(
          mainAxisAlignment:
              MainAxisAlignment.spaceBetween,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Items: $totalItems'),
                Text(
                  'Total: \₹${(totalAmount * 93).toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            ElevatedButton.icon(
              onPressed: showCart,
              icon: const Icon(Icons.shopping_cart),
              label: const Text('View Cart'),
            ),
          ],
        ),
      ),
    );
  }

  // Display shopping cart
  void showCart() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, updateSheet) {
            return SizedBox(
              height: 450,
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.all(15),
                    child: Text(
                      'Shopping Cart',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  Expanded(
                    child: ListView(
                      children: products
                          .where((p) => cart.containsKey(p.id))
                          .map((p) => ListTile(
                                title: Text(p.name),
                                subtitle: Text(
                                  'Quantity: ${cart[p.id]}',
                                ),
                                trailing: Text(
                                  '\₹${(p.price * 93 * cart[p.id]!).toStringAsFixed(2)}',
                                ),
                              ))
                          .toList(),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(15),
                    child: Text(
                      'Total Amount: \₹${(totalAmount * 93).toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
