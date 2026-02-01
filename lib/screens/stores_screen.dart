import 'package:flutter/material.dart';
import '../widgets/store_item.dart'; // استيراد عنصر المتجر
import '../database/database_helper.dart';
import '../models/store_model.dart';
import 'package:uuid/uuid.dart';

class StoresScreen extends StatefulWidget {
  const StoresScreen({super.key});

  @override
  State<StoresScreen> createState() => _StoresScreenState();
}

class _StoresScreenState extends State<StoresScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Store> _stores = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStores();
  }

  Future<void> _loadStores() async {
    try {
      final storesData = await _dbHelper.getStores();
      setState(() {
        _stores = storesData.map((data) => Store.fromMap(data)).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطأ في تحميل المتاجر: $e')),
      );
    }
  }

  void _showAddStoreDialog() {
    final _formKey = GlobalKey<FormState>();
    final _nameController = TextEditingController();
    final _descriptionController = TextEditingController();
    final _phoneController = TextEditingController();
    final _locationController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('إضافة متجر جديد'),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'اسم المتجر',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'يرجى إدخال اسم المتجر';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'وصف المتجر',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'يرجى إدخال وصف المتجر';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _phoneController,
                    decoration: const InputDecoration(
                      labelText: 'رقم الهاتف',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'يرجى إدخال رقم الهاتف';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _locationController,
                    decoration: const InputDecoration(
                      labelText: 'الموقع',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'يرجى إدخال الموقع';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (_formKey.currentState!.validate()) {
                  try {
                    final uuid = const Uuid();
                    final now = DateTime.now().toIso8601String();

                    final storeData = {
                      'id': uuid.v4(),
                      'name': _nameController.text.trim(),
                      'description': _descriptionController.text.trim(),
                      'phone': _phoneController.text.trim(),
                      'location': _locationController.text.trim(),
                      'rating': 0.0,
                      'createdAt': now,
                      'updatedAt': now,
                    };

                    await _dbHelper.insertStore(storeData);

                    // Clear the form
                    _nameController.clear();
                    _descriptionController.clear();
                    _phoneController.clear();
                    _locationController.clear();

                    Navigator.of(context).pop();

                    // Show success message after dialog is closed
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('تمت إضافة المتجر بنجاح')),
                      );
                    });

                    // Reload stores
                    await _loadStores();
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('خطأ في إضافة المتجر: $e')),
                    );
                  }
                }
              },
              child: const Text('إضافة'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'المتاجر',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                if (_stores.isEmpty)
                  const Center(
                    child: Text(
                      'لا توجد متاجر مضافة بعد',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  )
                else
                  ..._stores.map((store) => StoreItem(
                        name: store.name,
                        location: store.location,
                        rating: store.rating,
                      )),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddStoreDialog,
        child: const Icon(Icons.add), 
        tooltip: 'إضافة متجر',
      ));}  
}