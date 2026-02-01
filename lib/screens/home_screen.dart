// screens/home_screen.dart

import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:get/get.dart';
import 'dart:io';
import '../login.dart';
import 'home_summary_screen.dart';
import 'products_screen.dart';
import 'stores_screen.dart';
// import 'wallet_screen.dart';
// removed unused import 'profile_screen.dart'
import 'add_product_screen.dart';
import 'cart_screen.dart';
import 'settingspage.dart';
import '../providers/app_provider.dart';
import '../models/product_model.dart';

// بيانات التطبيق (مؤقتًا)
class AppData {
  static List<Map<String, dynamic>> cart = [];
  static List<Map<String, dynamic>> sales = [];
  static List<Map<String, dynamic>> notes = [];
}

class HomeScreen extends StatefulWidget {
  final String name;
  final String email;

  const HomeScreen({super.key, required this.name, required this.email});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  late final PageController _pageController;
  String? _productsFilterCategory;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);

    // Initialize some sample data if the app is empty
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeSampleData();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _initializeSampleData() {
    final appProvider = Provider.of<AppProvider>(context, listen: false);

    // Add sample products if none exist
    if (appProvider.products.isEmpty) {
      appProvider.setProducts([]);
    }
  }

  // إضافة منتج جديد
  Future<bool> _addProduct(
    String name,
    String price,
    String description,
    String category,
    int quantity,
    String? imagePath,
  ) async {
    final appProvider = Provider.of<AppProvider>(context, listen: false);

    final newProduct = Product(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      description: description,
      price: double.tryParse(price.replaceAll(' ريال', '')) ?? 0,
      quantity: quantity,
      category: category,
      imageUrl: imagePath ?? 'https://placehold.co/300/grey/white?text=جديد',
    );

    return await appProvider.addProduct(newProduct);
  }

  // الانتقال إلى تبويب معين
  void _navigateToTab(int index) {
    setState(() => _currentIndex = index);
    _pageController.jumpToPage(index);
  }

  // قائمة الصفحات
  List<Widget> _getPages() => [
    HomeSummaryScreen(
      name: widget.name,
      email: widget.email,
      onNavigateToProducts: () => _navigateToTab(1),
    ),
    ProductsScreen(initialCategory: _productsFilterCategory),
    StoresScreen(), // بدون const
  ];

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
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            'متجر ريم'.tr,
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
          leading: Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            ),
          ),
          actions: [
            // أيقونة السلة
            Consumer<AppProvider>(
              builder: (context, appProvider, child) {
                final cartCount = appProvider.cartItems.length;
                return Stack(
                  alignment: Alignment.topRight,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.shopping_cart),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const CartScreen()),
                        );
                      },
                    ),
                    if (cartCount > 0)
                      CircleAvatar(
                        radius: 9,
                        backgroundColor: Colors.red,
                        child: Text(
                          cartCount.toString(),
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),

        drawer: Drawer(
          child: Consumer<AppProvider>(
            builder: (context, appProvider, child) {
              return ListView(
                padding: EdgeInsets.zero,
                children: [
                  DrawerHeader(
                    decoration: const BoxDecoration(
                      color: Color.fromRGBO(146, 17, 17, 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.white,
                          backgroundImage:
                              appProvider.profilePicturePath != null
                              ? FileImage(File(appProvider.profilePicturePath!))
                              : null,
                          child: appProvider.profilePicturePath == null
                              ? const Icon(
                                  Icons.person,
                                  size: 40,
                                  color: Color.fromRGBO(146, 17, 17, 1),
                                )
                              : null,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          widget.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          widget.email,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Theme Mode Slider
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () =>
                                    appProvider.setThemeMode(ThemeMode.light),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      appProvider.themeMode == ThemeMode.light
                                      ? Colors.green
                                      : Colors.grey.shade200,
                                  foregroundColor:
                                      appProvider.themeMode == ThemeMode.light
                                      ? Colors.white
                                      : Colors.black,
                                ),
                                child: const Text('فاتح'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () =>
                                    appProvider.setThemeMode(ThemeMode.dark),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      appProvider.themeMode == ThemeMode.dark
                                      ? Colors.grey.shade900
                                      : Colors.grey.shade200,
                                  foregroundColor:
                                      appProvider.themeMode == ThemeMode.dark
                                      ? Colors.white
                                      : Colors.black,
                                ),
                                child: const Text('داكن'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.settings),
                    title: const Text('الإعدادات'),
                    onTap: () {
                      // Navigate to settings screen
                      Navigator.pop(context); // Close drawer
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SettingsPage()),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.help),
                    title: const Text('المساعدة'),
                    onTap: () {
                      // Navigate to help screen
                      Navigator.pop(context); // Close drawer
                      // Add navigation to help if available
                    },
                  ),

                  // 'حول التطبيق' removed as requested
                  ListTile(
                    leading: const Icon(Icons.logout),
                    title: const Text('تسجيل الخروج'),
                    onTap: () {
                      // Logout logic
                      Navigator.pop(context); // Close drawer
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const LoginPage()),
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ),

        body: PageView(
          controller: _pageController,
          onPageChanged: (index) {
            setState(() => _currentIndex = index);
          },
          children: _getPages(),
        ),

        bottomNavigationBar: Consumer<AppProvider>(
          builder: (context, appProvider, child) {
            return CurvedNavigationBar(
              index: _currentIndex,
              height: 60.0,
              items: const <Widget>[
                Icon(Icons.home, size: 30),
                Icon(Icons.inventory, size: 30),
                Icon(Icons.store, size: 30),
              ],
              color: appProvider.themeMode == ThemeMode.dark
                  ? const Color(0xFF1E1E1E)
                  : Colors.white,
              buttonBackgroundColor: Colors.pink,
              backgroundColor: appProvider.themeMode == ThemeMode.dark
                  ? const Color(0xFF121212)
                  : Colors.pink.shade100,
              animationCurve: Curves.easeInOut,
              animationDuration: const Duration(milliseconds: 600),
              onTap: (index) {
                setState(() => _currentIndex = index);
                _pageController.jumpToPage(index);
              },
              letIndexChange: (index) => true,
            );
          },
        ),

        // زر الإضافة العائم (فقط في صفحة المنتجات)
        floatingActionButton: _currentIndex == 1
            ? FloatingActionButton(
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddProductScreen()),
                  );

                  if (result != null && result is Map<String, dynamic>) {
                    final success = await _addProduct(
                      result['name'],
                      result['price'],
                      result['description'],
                      result['category'],
                      result['quantity'],
                      result['imagePath'],
                    );

                    if (success) {
                      // Show success message
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('تم إضافة المنتج بنجاح')),
                      );
                      // If the added product had a category, apply it as current filter
                      setState(() {
                        _productsFilterCategory = result['category'] as String?;
                      });
                    } else {
                      // Show error message
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('فشل في إضافة المنتج')),
                      );
                    }
                  }
                },
                child: const Icon(Icons.add),
              )
            : null,
      ),
    );
  }
}
