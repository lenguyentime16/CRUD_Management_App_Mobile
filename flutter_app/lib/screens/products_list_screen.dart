import 'package:flutter/material.dart';
import 'package:crud_mobile/services/api_service.dart';
import 'package:crud_mobile/utils/helpers.dart';
import 'package:crud_mobile/utils/constants.dart';
import 'package:crud_mobile/screens/add_edit_product_screen.dart';
import 'package:crud_mobile/screens/product_detail_screen.dart';

class Product {
  final String id;
  final String name;
  final String brand;
  final double price;
  final String? image;
  final String? description;

  Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.price,
    this.image,
    this.description,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      brand: json['brand'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      image: json['image'],
      description: json['description'],
    );
  }
}

class ProductsListScreen extends StatefulWidget {
  const ProductsListScreen({Key? key}) : super(key: key);

  @override
  State<ProductsListScreen> createState() => _ProductsListScreenState();
}

class _ProductsListScreenState extends State<ProductsListScreen> {
  List<Product> _products = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    print('Reloading products...');
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final result = await ApiService.getProducts();
      if (!mounted) return;

      if (result['success']) {
        final products = (result['data'] as List)
            .map((json) => Product.fromJson(json))
            .toList();
        setState(() {
          _products = products;
          _isLoading = false;
        });
        print('Products loaded: ${products.length} items');
      } else {
        setState(() {
          _error = result['error'];
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteProduct(String id, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text('Delete "$name"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      LoadingDialog.show(context, 'Deleting...');
      final result = await ApiService.deleteProduct(id);
      if (mounted) {
        LoadingDialog.hide(context);
        if (result['success']) {
          SnackBarHelper.showSuccess(context, 'Product deleted');
          _loadProducts();
        } else {
          SnackBarHelper.showError(context, result['error']);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
      ),
      body: RefreshIndicator(
        onRefresh: () async => _loadProducts(),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error, size: 64, color: Colors.red),
                        const SizedBox(height: 16),
                        Text('Error: $_error'),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadProducts,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  )
                : _products.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.shopping_bag_outlined,
                                size: 64, color: Colors.grey[400]),
                            const SizedBox(height: 16),
                            Text('No products',
                                style: TextStyle(color: Colors.grey[600])),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(8),
                        itemCount: _products.length,
                        itemBuilder: (context, index) {
                          final product = _products[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            child: ListTile(
                              leading: product.image != null &&
                                      product.image!.isNotEmpty
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.network(
                                        AppConstants.buildImageUrl(
                                            product.image),
                                        width: 48,
                                        height: 48,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Container(
                                          width: 48,
                                          height: 48,
                                          decoration: BoxDecoration(
                                            color: Colors.grey[300],
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child:
                                              const Icon(Icons.phone_android),
                                        ),
                                      ),
                                    )
                                  : Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        color: Colors.grey[300],
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(Icons.phone_android),
                                    ),
                              title: Text(product.name),
                              subtitle:
                                  Text('\$${product.price.toStringAsFixed(2)}'),
                              onTap: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ProductDetailScreen(
                                        productId: product.id),
                                  ),
                                );
                                if (result == true) {
                                  // Wait for navigation to complete before reloading
                                  await Future.delayed(
                                      const Duration(milliseconds: 300));
                                  if (mounted) {
                                    _loadProducts();
                                  }
                                }
                              },
                              trailing: PopupMenuButton(
                                itemBuilder: (context) => [
                                  PopupMenuItem(
                                    child: const Text('Edit'),
                                    onTap: () async {
                                      final result = await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              AddEditProductScreen(
                                                  productId: product.id),
                                        ),
                                      );
                                      if (result == true) {
                                        // Wait for navigation to complete before reloading
                                        await Future.delayed(
                                            const Duration(milliseconds: 300));
                                        if (mounted) {
                                          _loadProducts();
                                        }
                                      }
                                    },
                                  ),
                                  PopupMenuItem(
                                    child: const Text('Delete',
                                        style: TextStyle(color: Colors.red)),
                                    onTap: () => _deleteProduct(
                                        product.id, product.name),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddEditProductScreen(),
            ),
          );
          if (result == true) {
            // Wait for navigation to complete before reloading
            await Future.delayed(const Duration(milliseconds: 300));
            if (mounted) {
              _loadProducts();
            }
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
