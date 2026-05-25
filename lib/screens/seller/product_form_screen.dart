import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import '../../models/product_model.dart';
import '../../services/auth_service.dart';
import '../../services/product_service.dart';
import '../../utils/app_theme.dart';

class ProductFormScreen extends StatefulWidget {
  final String? productId;
  const ProductFormScreen({super.key, this.productId});

  bool get isEdit => productId != null;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _stockCtrl = TextEditingController();
  bool _isLoading = false;
  bool _initialised = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialised && widget.isEdit) {
      _initialised = true;
      final box = Hive.box<ProductModel>('products');
      final product = box.get(widget.productId!);
      if (product != null) {
        _titleCtrl.text = product.title;
        _priceCtrl.text = product.price.toString();
        _stockCtrl.text = product.stock.toString();
      }
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _priceCtrl.dispose();
    _stockCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final auth = context.read<AuthService>();
    final productService = context.read<ProductService>();

    final price = double.tryParse(_priceCtrl.text) ?? 0;
    final stock = int.tryParse(_stockCtrl.text) ?? 0;

    String? error;
    if (widget.isEdit) {
      error = await productService.updateProduct(
        productId: widget.productId!,
        title: _titleCtrl.text,
        price: price,
        stock: stock,
      );
    } else {
      error = await productService.createProduct(
        sellerId: auth.currentUser!.id,
        title: _titleCtrl.text,
        price: price,
        stock: stock,
      );
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: AppTheme.errorRed),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.isEdit
              ? 'Product updated!'
              : 'Product created!'),
          backgroundColor: AppTheme.primaryGreen,
        ),
      );
      context.go('/seller/products');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEdit ? 'Edit Product' : 'New Product'),
        leading: BackButton(onPressed: () => context.go('/seller/products')),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.inventory_2,
                      size: 34, color: AppTheme.primaryGreen),
                ),
              ),
              const SizedBox(height: 24),

              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Product Title *',
                  prefixIcon: Icon(Icons.label_outline),
                  hintText: 'e.g. Wireless Headphones',
                ),
                textCapitalization: TextCapitalization.words,
                validator: (v) {
                  if (v == null || v.trim().isEmpty)
                    return 'Title is required';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _priceCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                decoration: const InputDecoration(
                  labelText: 'Price *',
                  prefixIcon: Icon(Icons.currency_rupee),
                  hintText: 'e.g. 999.00',
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Price is required';
                  final val = double.tryParse(v);
                  if (val == null || val <= 0)
                    return 'Price must be greater than 0';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _stockCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Stock Quantity *',
                  prefixIcon: Icon(Icons.inventory),
                  hintText: 'e.g. 50',
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Stock is required';
                  final val = int.tryParse(v);
                  if (val == null || val < 0)
                    return 'Stock must be 0 or more';
                  return null;
                },
              ),
              const SizedBox(height: 32),

              ElevatedButton.icon(
                onPressed: _isLoading ? null : _save,
                icon: Icon(widget.isEdit ? Icons.save : Icons.add_circle),
                label: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2),
                      )
                    : Text(widget.isEdit ? 'Save Changes' : 'Create Product'),
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryGreen),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => context.go('/seller/products'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey.shade200,
                  foregroundColor: Colors.grey.shade700,
                ),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
