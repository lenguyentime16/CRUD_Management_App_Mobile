import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:crud_mobile/services/api_service.dart';
import 'package:crud_mobile/utils/helpers.dart';

class AddEditProductScreen extends StatefulWidget {
  final String? productId;

  const AddEditProductScreen({Key? key, this.productId}) : super(key: key);

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  final _nameController = TextEditingController();
  final _brandController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();

  File? _selectedImage;
  bool _isLoading = false;
  Uint8List? _webImageBytes;
  String? _webImageName;
  String? _existingImageUrl; // Lưu URL ảnh cũ khi chỉnh sửa

  @override
  void initState() {
    super.initState();
    print('DEBUG: AddEditProductScreen init - productId: ${widget.productId}');
    if (widget.productId != null) {
      print('DEBUG: Loading product data for ID: ${widget.productId}');
      // Delay gọi _loadProductData cho đến khi build frame xong
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadProductData();
      });
    } else {
      print('DEBUG: No productId - creating new product');
    }
  }

  Future<void> _loadProductData() async {
    print('DEBUG: _loadProductData called');
    LoadingDialog.show(context, 'Loading...');
    final result = await ApiService.getProductById(widget.productId!);
    print('DEBUG: API result: $result');
    if (mounted) {
      LoadingDialog.hide(context);
      if (result['success']) {
        final product = result['data'];
        print('DEBUG: Product data: $product');
        setState(() {
          _nameController.text = product['name'] ?? '';
          _brandController.text = product['brand'] ?? '';
          _priceController.text = product['price']?.toString() ?? '';
          _descriptionController.text = product['description'] ?? '';
          // Lưu URL ảnh cũ - chuyển đổi từ đường dẫn relative sang full URL
          if (product['image'] != null &&
              product['image'].toString().isNotEmpty) {
            String imagePath = product['image'].toString();
            // Nếu là đường dẫn relative, thêm base URL
            if (!imagePath.startsWith('http')) {
              imagePath =
                  'http://192.168.1.27:3000${imagePath.startsWith('/') ? '' : '/'}$imagePath';
            }
            _existingImageUrl = imagePath;
            print('DEBUG: Full image URL set: $_existingImageUrl');
          }
        });
      } else {
        print('DEBUG: API error: ${result['error']}');
        SnackBarHelper.showError(context, result['error']);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      if (kIsWeb) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _webImageBytes = bytes;
          _webImageName = pickedFile.name;
        });
        print(
            'Web image picked: ${pickedFile.name}, size: ${bytes.length} bytes');
      } else {
        setState(() => _selectedImage = File(pickedFile.path));
        print('Mobile image picked: ${pickedFile.path}');
      }
    } else {
      print('No image selected');
    }
  }

  Future<void> _submit() async {
    if (_nameController.text.isEmpty ||
        _brandController.text.isEmpty ||
        _priceController.text.isEmpty) {
      SnackBarHelper.showError(context, 'Name, brand, and price are required');
      return;
    }

    setState(() => _isLoading = true);
    print(
        'Submitting product: name=${_nameController.text}, brand=${_brandController.text}');

    Map<String, dynamic> result;
    final price = double.tryParse(_priceController.text) ?? 0.0;

    if (widget.productId == null) {
      // Create
      result = await ApiService.createProduct(
        name: _nameController.text,
        brand: _brandController.text,
        price: price,
        description: _descriptionController.text.isNotEmpty
            ? _descriptionController.text
            : null,
        imageFile: _selectedImage,
        webImageBytes: _webImageBytes,
        webImageName: _webImageName,
      );
    } else {
      // Update
      result = await ApiService.updateProduct(
        id: widget.productId!,
        name: _nameController.text,
        brand: _brandController.text,
        price: price,
        description: _descriptionController.text.isNotEmpty
            ? _descriptionController.text
            : null,
        imageFile: _selectedImage,
        webImageBytes: _webImageBytes,
        webImageName: _webImageName,
      );
    }

    if (mounted) {
      setState(() => _isLoading = false);
      if (result['success']) {
        print('Product created/updated successfully, returning true');
        SnackBarHelper.showSuccess(
          context,
          widget.productId == null ? 'Product created' : 'Product updated',
        );
        print('Popping with result: true');
        Navigator.pop(context, true);
      } else {
        SnackBarHelper.showError(context, result['error']);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.productId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Product' : 'Add Product'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Picker
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: (_selectedImage != null || _webImageBytes != null)
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: kIsWeb && _webImageBytes != null
                            ? Image.memory(
                                _webImageBytes!,
                                fit: BoxFit.cover,
                              )
                            : Image.file(
                                _selectedImage!,
                                fit: BoxFit.cover,
                              ),
                      )
                    : (_existingImageUrl != null &&
                            _existingImageUrl!.isNotEmpty)
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              _existingImageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.image_not_supported,
                                        color: Colors.grey[600], size: 40),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Image Error',
                                      style: TextStyle(color: Colors.grey[600]),
                                    ),
                                  ],
                                );
                              },
                            ),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.camera_alt,
                                  color: Colors.grey[600], size: 40),
                              const SizedBox(height: 8),
                              Text(
                                'Add Photo',
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ],
                          ),
              ),
            ),
            const SizedBox(height: 24),

            // Name
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Product Name',
                hintText: 'e.g., iPhone 15 Pro',
                prefixIcon: const Icon(Icons.phone_android),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 12),

            // Brand
            TextField(
              controller: _brandController,
              decoration: InputDecoration(
                labelText: 'Brand',
                hintText: 'e.g., Apple',
                prefixIcon: const Icon(Icons.business),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 12),

            // Price
            TextField(
              controller: _priceController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Price (\$)',
                hintText: '999.99',
                prefixIcon: const Icon(Icons.attach_money),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 12),

            // Description
            TextField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Description',
                hintText: 'Product details',
                prefixIcon: const Icon(Icons.description),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 32),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : Text(isEdit ? 'Update Product' : 'Create Product'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
