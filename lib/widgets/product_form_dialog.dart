import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/product_model.dart';
import 'product_image.dart';

class ProductFormResult {
  const ProductFormResult({
    required this.name,
    required this.category,
    required this.origin,
    required this.process,
    required this.roastLevel,
    required this.tastingNotes,
    required this.weightGram,
    required this.price,
    required this.stock,
    required this.discountPercent,
    required this.imageUrl,
  });

  final String name;
  final String category;
  final String origin;
  final String process;
  final String roastLevel;
  final String tastingNotes;
  final int weightGram;
  final int price;
  final int stock;
  final int discountPercent;
  final String imageUrl;
}

class ProductFormDialog extends StatefulWidget {
  const ProductFormDialog({super.key, this.product});

  final ProductModel? product;

  @override
  State<ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<ProductFormDialog> {
  static const List<String> _categories = ['Arabica', 'Robusta', 'House Blend'];
  static final RegExp _pricePattern = RegExp(r'^\d+$|^\d{1,3}(?:\.\d{3})+$');
  static const List<String> _roastLevels = [
    'Light Roast',
    'Light to Medium',
    'Medium Roast',
    'Medium',
    'Medium to Dark',
    'Dark Roast',
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _originController;
  late final TextEditingController _processController;
  late final TextEditingController _weightController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;
  late final TextEditingController _discountController;
  late final TextEditingController _notesController;
  late final TextEditingController _imageUrlController;

  late String _selectedCategory;
  late String _selectedRoastLevel;
  final ImagePicker _imagePicker = ImagePicker();

  Future<void> _pickImageFromGallery() async {
    try {
      final picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (picked == null) return;
      String value;
      if (kIsWeb) {
        final bytes = await picked.readAsBytes();
        value = 'data:image/jpeg;base64,${base64Encode(bytes)}';
      } else {
        value = picked.path;
      }
      if (!mounted) return;
      setState(() {
        _imageUrlController.text = value;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memilih foto dari galeri: $e')),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _nameController = TextEditingController(text: product?.name ?? '');
    _originController = TextEditingController(text: product?.origin ?? '');
    _processController = TextEditingController(
      text: product?.process.isNotEmpty == true ? product!.process : 'Natural',
    );
    _weightController = TextEditingController(
      text: '${product?.weightGram ?? 1000}',
    );
    _priceController = TextEditingController(
      text: product != null ? '${product.price}' : '',
    );
    _stockController = TextEditingController(
      text: product != null ? '${product.stock}' : '',
    );
    _discountController = TextEditingController(
      text: '${product?.discountPercent ?? 0}',
    );
    _notesController = TextEditingController(text: product?.description ?? '');
    _imageUrlController = TextEditingController(
      text: product?.imageUrl ?? kAvailableProductImages.first.assetPath,
    );

    _selectedCategory =
        product != null && _categories.contains(product.category)
        ? product.category
        : _categories.first;
    _selectedRoastLevel =
        product != null && _roastLevels.contains(product.roastLevel)
        ? product.roastLevel
        : 'Medium Roast';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _originController.dispose();
    _processController.dispose();
    _weightController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _discountController.dispose();
    _notesController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  void _submit() {
    final price = _parsePrice(_priceController.text);
    if (!_formKey.currentState!.validate() || price == null) return;
    Navigator.of(context).pop(
      ProductFormResult(
        name: _nameController.text.trim(),
        category: _selectedCategory,
        origin: _originController.text.trim(),
        process: _processController.text.trim(),
        roastLevel: _selectedRoastLevel,
        tastingNotes: _notesController.text.trim(),
        weightGram: int.parse(_weightController.text.trim()),
        price: price,
        stock: int.parse(_stockController.text.trim()),
        discountPercent: int.parse(_discountController.text.trim()),
        imageUrl: _imageUrlController.text.trim(),
      ),
    );
  }

  int? _parsePrice(String? value) {
    final normalized = value?.trim() ?? '';
    if (!_pricePattern.hasMatch(normalized)) return null;
    return int.tryParse(normalized.replaceAll('.', ''));
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.product != null;
    return AlertDialog(
      title: Text(isEdit ? 'Edit Produk' : 'Tambah Produk Baru'),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: ProductImage(
                    imageUrl: _imageUrlController.text,
                    width: 110,
                    height: 110,
                    fit: BoxFit.cover,
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                const SizedBox(height: 10),
                Center(
                  child: OutlinedButton.icon(
                    onPressed: _pickImageFromGallery,
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Pilih Foto dari Galeri'),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Atau Pilih Foto Produk Bawaan',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  height: 64,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: kAvailableProductImages.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, index) {
                      final option = kAvailableProductImages[index];
                      final selected =
                          _imageUrlController.text.trim() == option.assetPath;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _imageUrlController.text = option.assetPath;
                          });
                        },
                        child: Container(
                          width: 60,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: selected
                                  ? const Color(0xFFD98A29)
                                  : Colors.grey.shade300,
                              width: selected ? 2.5 : 1,
                            ),
                          ),
                          child: Tooltip(
                            message: option.label,
                            child: ProductImage(
                              imageUrl: option.assetPath,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              borderRadius: BorderRadius.circular(8),
                              fallbackIconSize: 24,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _imageUrlController,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Path Asset / URL Foto',
                    hintText: 'assets/images/... atau https://...',
                    isDense: true,
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Foto produk wajib dipilih atau diisi'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Produk',
                    isDense: true,
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Nama produk wajib diisi'
                      : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Kategori',
                    isDense: true,
                  ),
                  items: _categories
                      .map(
                        (cat) => DropdownMenuItem(value: cat, child: Text(cat)),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedCategory = value);
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _originController,
                  decoration: const InputDecoration(
                    labelText: 'Asal Kopi (Origin)',
                    isDense: true,
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Asal kopi wajib diisi'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _processController,
                  decoration: const InputDecoration(
                    labelText: 'Proses Pengolahan',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _selectedRoastLevel,
                  decoration: const InputDecoration(
                    labelText: 'Roast Level',
                    isDense: true,
                  ),
                  items: _roastLevels
                      .map(
                        (level) =>
                            DropdownMenuItem(value: level, child: Text(level)),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedRoastLevel = value);
                    }
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _weightController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Berat (gram)',
                          isDense: true,
                        ),
                        validator: (value) {
                          final parsed = int.tryParse(value?.trim() ?? '');
                          if (parsed == null || parsed <= 0) {
                            return 'Berat > 0';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _priceController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Harga (Rp)',
                          hintText: 'Contoh: 120000 atau 120.000',
                          isDense: true,
                        ),
                        validator: (value) {
                          final parsed = _parsePrice(value);
                          if (parsed == null || parsed <= 0) {
                            return 'Harga > 0';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _stockController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Stok',
                          isDense: true,
                        ),
                        validator: (value) {
                          final parsed = int.tryParse(value?.trim() ?? '');
                          if (parsed == null || parsed < 0) {
                            return 'Stok >= 0';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _discountController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Diskon (%)',
                          isDense: true,
                        ),
                        validator: (value) {
                          final parsed = int.tryParse(value?.trim() ?? '');
                          if (parsed == null || parsed < 0 || parsed > 100) {
                            return '0 - 100';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Catatan Rasa / Deskripsi',
                    isDense: true,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _submit,
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF2B1610),
            foregroundColor: Colors.white,
          ),
          child: Text(isEdit ? 'Simpan Perubahan' : 'Tambah Produk'),
        ),
      ],
    );
  }
}
