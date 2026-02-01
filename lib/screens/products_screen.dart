import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:get/get.dart';
import 'dart:io';
// removed unused import '../widgets/product_card.dart'
import '../models/product_model.dart';
import '../providers/app_provider.dart';
import '../utils/error_widget.dart';

class ProductsScreen extends StatefulWidget {
  final String? initialCategory;

  const ProductsScreen({super.key, this.initialCategory});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  late TextEditingController _searchController;
  String _searchQuery = '';
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    // Apply initial category if provided
    _selectedCategory = widget.initialCategory;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.fromRGBO(146, 17, 17, 1),
            Color.fromRGBO(255, 105, 180, 1),
            Color.fromRGBO(255, 182, 193, 1),
          ],
        ),
      ),
      child: Consumer<AppProvider>(
        builder: (context, appProvider, child) {
          final filteredProducts = appProvider.products.where((product) {
            final matchesSearch =
                product.name.contains(_searchQuery) ||
                product.category.contains(_searchQuery);
            final matchesCategory = _selectedCategory == null
                ? true
                : product.category == _selectedCategory;
            return matchesSearch && matchesCategory;
          }).toList();

          return Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              title: Text(
                'المنتجات'.tr,
                style: const TextStyle(color: Colors.white),
              ),
              backgroundColor: Colors.transparent,
              foregroundColor: Colors.white,
              elevation: 0,
              actions: [
                IconButton(
                  icon: const Icon(Icons.filter_list),
                  onPressed: () => _showFilterDialog(context),
                ),
              ],
            ),
            body: Column(
              children: [
                // شريط البحث
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() => _searchQuery = value);
                    },
                    decoration: InputDecoration(
                      hintText: 'ابحث عن منتجاتك'.tr,
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.9),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),

                // محتوى المنتجات
                Expanded(
                  child: filteredProducts.isEmpty
                      ? EmptyStateWidget(
                          message: _searchQuery.isEmpty
                              ? 'لا توجد منتجات'
                              : 'لا توجد منتجات مطابقة للبحث',
                          icon: Icons.inventory_2_outlined,
                        )
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            // تحديد عدد الأعمدة بناءً على عرض الشاشة
                            final crossAxisCount = constraints.maxWidth > 1000
                                ? 3
                                : 1;

                            return GridView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: filteredProducts.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: crossAxisCount,
                                    crossAxisSpacing: 16,
                                    mainAxisSpacing: 16,
                                    childAspectRatio: 1.0,
                                  ),
                              itemBuilder: (context, index) {
                                final product = filteredProducts[index];
                                return _buildProductCard(
                                  context,
                                  product,
                                  appProvider,
                                );
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductCard(
    BuildContext context,
    Product product,
    AppProvider appProvider,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // صورة المنتج
          Expanded(
            flex: 2,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                image: DecorationImage(
                  image: product.imageUrl.startsWith('http')
                      ? NetworkImage(product.imageUrl)
                      : (product.imageUrl.startsWith('images/') ||
                            product.imageUrl.startsWith('assets/'))
                      ? AssetImage(product.imageUrl)
                      : FileImage(File(product.imageUrl)),
                  fit: BoxFit.fill,
                  onError: (exception, stackTrace) {
                    // Fallback to a placeholder if image fails to load
                    debugPrint('Error loading image: $exception');
                  },
                ),
              ),
            ),
          ),

          // معلومات المنتج
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.description,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${product.price.toStringAsFixed(0)} ريال',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'الكمية: ${product.quantity}',
                    style: TextStyle(
                      fontSize: 12,
                      color: product.quantity > 0 ? Colors.grey : Colors.red,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: product.quantity > 0
                              ? () => _addToCart(context, product, appProvider)
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text('إضافة للسلة'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () =>
                              _deleteProduct(context, product, appProvider),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text('حذف'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _addToCart(
    BuildContext context,
    Product product,
    AppProvider appProvider,
  ) {
    appProvider.addToCart(product, 1); // Add 1 quantity by default

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم إضافة ${product.name} للسلة'),
        duration: const Duration(seconds: 2),
        action: SnackBarAction(
          label: 'عرض السلة',
          onPressed: () {
            // الانتقال للسلة
            Navigator.of(context).pushNamed('/cart');
          },
        ),
      ),
    );
  }

  void _deleteProduct(
    BuildContext context,
    Product product,
    AppProvider appProvider,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف المنتج'),
        content: Text('هل أنت متأكد من حذف ${product.name}؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await appProvider.deleteProduct(product.id);
              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('تم حذف ${product.name}')),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('فشل في حذف المنتج')),
                );
              }
            },
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تصفية المنتجات'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('اختر التصنيف:'),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: [
                FilterChip(
                  label: const Text('جميع المنتجات'),
                  selected: _selectedCategory == null,
                  onSelected: (selected) {
                    setState(() => _selectedCategory = null);
                    Navigator.pop(context);
                  },
                ),
                FilterChip(
                  label: const Text('ملابس نسائية'),
                  selected: _selectedCategory == 'ملابس نسائية',
                  onSelected: (selected) {
                    setState(
                      () =>
                          _selectedCategory = selected ? 'ملابس نسائية' : null,
                    );
                    Navigator.pop(context);
                  },
                ),
                FilterChip(
                  label: const Text('ملابس بناتي'),
                  selected: _selectedCategory == 'ملابس بناتي',
                  onSelected: (selected) {
                    setState(
                      () => _selectedCategory = selected ? 'ملابس بناتي' : null,
                    );
                    Navigator.pop(context);
                  },
                ),
                FilterChip(
                  label: const Text('أحذية'),
                  selected: _selectedCategory == 'أحذية',
                  onSelected: (selected) {
                    setState(
                      () => _selectedCategory = selected ? 'أحذية' : null,
                    );
                    Navigator.pop(context);
                  },
                ),
                FilterChip(
                  label: const Text('ملابس أطفال'),
                  selected: _selectedCategory == 'ملابس أطفال',
                  onSelected: (selected) {
                    setState(
                      () => _selectedCategory = selected ? 'ملابس أطفال' : null,
                    );
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('إغلاق'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
