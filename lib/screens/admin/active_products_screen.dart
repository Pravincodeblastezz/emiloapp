import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/product_service.dart';
import '../../models/product_model.dart';
import '../../utils/app_theme.dart';
import '../../widgets/state_widgets.dart';

class ActiveProductsScreen extends StatefulWidget {
  const ActiveProductsScreen({super.key});

  @override
  State<ActiveProductsScreen> createState() => _ActiveProductsScreenState();
}

class _ActiveProductsScreenState extends State<ActiveProductsScreen> {
  String _filter = 'active';

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final productService = context.watch<ProductService>();

    final allProducts = productService.getAllProducts();
    final displayProducts = _filter == 'active'
        ? allProducts.where((p) => p.isActive).toList()
        : allProducts;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        leading: BackButton(onPressed: () => context.go('/admin')),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'active', label: Text('Active Only')),
                ButtonSegment(value: 'all', label: Text('All Products')),
              ],
              selected: {_filter},
              onSelectionChanged: (s) => setState(() => _filter = s.first),
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected))
                    return Colors.white;
                  return Colors.transparent;
                }),
                foregroundColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected))
                    return AppTheme.primaryBlue;
                  return Colors.white70;
                }),
              ),
            ),
          ),
        ),
      ),
      body: displayProducts.isEmpty
          ? EmptyStateWidget(
              message: _filter == 'active'
                  ? 'No active products.'
                  : 'No products found.',
              icon: Icons.inventory_2_outlined,
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: displayProducts.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final product = displayProducts[i];
                final seller = auth
                    .getAllSellers()
                    .firstWhere((s) => s.id == product.sellerId,
                        orElse: () => throw Exception('Seller not found'));

                return _ProductCard(product: product, sellerEmail: seller.email,
                    shopName: seller.shopName);
              },
            ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final ProductModel product;
  final String sellerEmail;
  final String? shopName;

  const _ProductCard({
    required this.product,
    required this.sellerEmail,
    this.shopName,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    product.title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                InfoChip(
                  label: product.isActive ? 'Active' : 'Inactive',
                  color: product.isActive
                      ? AppTheme.primaryGreen
                      : Colors.grey,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _InfoPill(
                    icon: Icons.attach_money,
                    label: '₹${product.price.toStringAsFixed(2)}',
                    color: AppTheme.primaryGreen),
                const SizedBox(width: 8),
                _InfoPill(
                    icon: Icons.inventory,
                    label: 'Stock: ${product.stock}',
                    color: AppTheme.primaryBlue),
              ],
            ),
            const Divider(height: 16),
            Row(
              children: [
                const Icon(Icons.store, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  shopName ?? sellerEmail,
                  style: TextStyle(
                      color: Colors.grey.shade600, fontSize: 12),
                ),
                const Spacer(),
                Text(
                  'Updated ${_formatDate(product.updatedAt)}',
                  style: TextStyle(
                      color: Colors.grey.shade400, fontSize: 11),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}

class _InfoPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoPill(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(
                  color: color,
                  fontSize: 13,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
