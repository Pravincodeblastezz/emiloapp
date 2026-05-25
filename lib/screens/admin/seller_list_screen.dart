import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/product_service.dart';
import '../../models/user_model.dart';
import '../../utils/app_theme.dart';
import '../../widgets/state_widgets.dart';

class SellerListScreen extends StatelessWidget {
  const SellerListScreen({super.key});

  Future<void> _toggleActive(
    BuildContext context,
    UserModel seller,
    AuthService auth,
    ProductService productService,
  ) async {
    final action = seller.isActive ? 'deactivate' : 'activate';
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${action[0].toUpperCase()}${action.substring(1)} Seller'),
        content: Text(
            'Are you sure you want to $action "${seller.email}"?'
            '${seller.isActive ? '\n\nTheir products will be hidden.' : ''}'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  seller.isActive ? AppTheme.errorRed : AppTheme.primaryGreen,
            ),
            child: Text(action[0].toUpperCase() + action.substring(1)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final willDeactivate = seller.isActive;
      final error = await auth.toggleSellerActive(seller.id);
      if (error == null && willDeactivate) {
        await productService.setSellerProductsActive(seller.id, false);
      } else if (error == null && !willDeactivate) {
        await productService.setSellerProductsActive(seller.id, true);
      }
      if (error != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error), backgroundColor: AppTheme.errorRed),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final productService = context.watch<ProductService>();
    final sellers = auth.getAllSellers();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Sellers'),
        leading: BackButton(onPressed: () => context.go('/admin')),
      ),
      body: sellers.isEmpty
          ? const EmptyStateWidget(
              message: 'No sellers yet.\nCreate one from the dashboard.',
              icon: Icons.people_outline,
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: sellers.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final seller = sellers[i];
                final productCount = productService
                    .getSellerProducts(seller.id)
                    .length;

                return Card(
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor: seller.isActive
                          ? AppTheme.primaryBlue.withOpacity(0.12)
                          : Colors.grey.shade200,
                      child: Text(
                        seller.email[0].toUpperCase(),
                        style: TextStyle(
                          color: seller.isActive
                              ? AppTheme.primaryBlue
                              : Colors.grey,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            seller.shopName ?? seller.email,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color:
                                  seller.isActive ? null : Colors.grey,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        InfoChip(
                          label: seller.isActive ? 'Active' : 'Inactive',
                          color: seller.isActive
                              ? AppTheme.primaryGreen
                              : Colors.grey,
                        ),
                      ],
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(seller.email,
                            style: TextStyle(
                                color: Colors.grey.shade600, fontSize: 12)),
                        if (seller.shopAddress != null)
                          Text(seller.shopAddress!,
                              style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 12)),
                        const SizedBox(height: 4),
                        Text('$productCount products',
                            style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                    trailing: IconButton(
                      icon: Icon(
                        seller.isActive
                            ? Icons.block
                            : Icons.check_circle_outline,
                        color: seller.isActive
                            ? AppTheme.errorRed
                            : AppTheme.primaryGreen,
                      ),
                      tooltip: seller.isActive ? 'Deactivate' : 'Activate',
                      onPressed: () => _toggleActive(
                          context, seller, auth, productService),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
