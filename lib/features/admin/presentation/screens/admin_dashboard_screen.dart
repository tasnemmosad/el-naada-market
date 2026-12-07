import 'package:flutter/material.dart';

import 'package:el_nada_market/core/theme/app_colors.dart';
import 'package:el_nada_market/features/auth/domain/entities/auth_user.dart';
import 'package:el_nada_market/features/admin/presentation/screens/admin_products_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  final AuthUser user;
  final VoidCallback onLogout;

  const AdminDashboardScreen({
    super.key,
    required this.user,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,

        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          title: const Text(
            'لوحة تحكم المدير',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              onPressed: onLogout,
              icon: const Icon(Icons.logout),
              tooltip: 'تسجيل الخروج',
            ),
          ],
        ),

        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // WELCOME SECTION
              _buildWelcomeSection(),

              const SizedBox(height: 24),

              const Text(
                'إدارة المتجر',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),

              const SizedBox(height: 16),

              // PRODUCTS
              _dashboardCard(
                icon: Icons.inventory_2_outlined,
                title: 'إدارة المنتجات',
                subtitle: 'عرض وإضافة وتعديل المنتجات',
                onTap: () {
                  _navigateToProducts(context);
                },
              ),

              const SizedBox(height: 12),

              // PRICES
              _dashboardCard(
                icon: Icons.price_change_outlined,
                title: 'إدارة الأسعار',
                subtitle: 'عرض المنتجات وإضافة أسعار جديدة',
                onTap: () {
                  _navigateToPrices(context);
                },
              ),

              const SizedBox(height: 12),

              // USERS
              _dashboardCard(
                icon: Icons.people_outline,
                title: 'المستخدمون',
                subtitle: 'إدارة حسابات المستخدمين',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('إدارة المستخدمين لم يتم تنفيذها بعد'),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // WELCOME SECTION
  Widget _buildWelcomeSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primaryGreen,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'أهلاً بك في لوحة الإدارة',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            user.nickname,
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),

          const SizedBox(height: 4),

          const Text(
            'يمكنك إدارة المنتجات والأسعار من هنا',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  // NAVIGATE TO PRODUCTS
  void _navigateToProducts(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AdminProductsScreen()),
    );
  }

  // NAVIGATE TO PRICES
  void _navigateToPrices(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AdminProductsScreen(managePrices: true),
      ),
    );
  }

  // DASHBOARD CARD
  Widget _dashboardCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),

        leading: CircleAvatar(
          backgroundColor: AppColors.primaryGreen.withValues(alpha: 0.12),
          child: Icon(icon, color: AppColors.primaryGreen),
        ),

        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),

        subtitle: Text(subtitle),

        trailing: const Icon(Icons.arrow_forward_ios, size: 16),

        onTap: onTap,
      ),
    );
  }
}
