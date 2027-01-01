import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/custom_card.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Profile card ──────────────────────────────────────────────
            CustomCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                    child: const Text(
                      'M',
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary),
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Mahesh',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.navy)),
                        SizedBox(height: 2),
                        Text('Sri Murugan Stores',
                            style: TextStyle(
                                fontSize: 13, color: AppColors.textMedium)),
                        SizedBox(height: 2),
                        Text('Pudukkottai, Tamil Nadu',
                            style: TextStyle(
                                fontSize: 11, color: AppColors.textLight)),
                      ],
                    ),
                  ),
                  Icon(Icons.edit_rounded,
                      size: 20,
                      color: AppColors.primary.withValues(alpha: 0.7)),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Business section ──────────────────────────────────────────
            _sectionHeader('Business'),
            const SizedBox(height: 10),
            _menuTile(
                icon: Icons.store_rounded,
                color: AppColors.primary,
                title: 'Business Profile',
                subtitle: 'Name, address, GSTIN'),
            _menuTile(
                icon: Icons.picture_as_pdf_rounded,
                color: const Color(0xFF7B1FA2),
                title: 'Invoice Settings',
                subtitle: 'Template, logo, terms'),
            _menuTile(
                icon: Icons.local_shipping_rounded,
                color: const Color(0xFF00897B),
                title: 'Suppliers',
                subtitle: 'Manage supplier list'),
            const SizedBox(height: 20),

            // ── Accounts section ──────────────────────────────────────────
            _sectionHeader('Accounts & Finance'),
            const SizedBox(height: 10),
            _menuTile(
                icon: Icons.account_balance_rounded,
                color: const Color(0xFFF57C00),
                title: 'Bank Accounts',
                subtitle: 'UPI, bank & payment modes'),
            _menuTile(
                icon: Icons.percent_rounded,
                color: const Color(0xFFE53935),
                title: 'GST Settings',
                subtitle: 'Tax slabs & HSN codes'),
            _menuTile(
                icon: Icons.category_rounded,
                color: const Color(0xFF0097A7),
                title: 'Item Categories',
                subtitle: 'Organise your products'),
            const SizedBox(height: 20),

            // ── App section ───────────────────────────────────────────────
            _sectionHeader('App'),
            const SizedBox(height: 10),
            _menuTile(
                icon: Icons.notifications_rounded,
                color: const Color(0xFF1565D8),
                title: 'Notifications',
                subtitle: 'Alerts & reminders'),
            _menuTile(
                icon: Icons.backup_rounded,
                color: const Color(0xFF00897B),
                title: 'Backup & Restore',
                subtitle: 'Google Drive sync'),
            _menuTile(
                icon: Icons.help_outline_rounded,
                color: const Color(0xFF7B1FA2),
                title: 'Help & Support',
                subtitle: 'FAQs & contact us'),
            _menuTile(
                icon: Icons.info_outline_rounded,
                color: AppColors.textMedium,
                title: 'About Bilzet',
                subtitle: 'Version 1.0.0'),
            const SizedBox(height: 24),

            // ── Logout ────────────────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.logout_rounded,
                    size: 18, color: AppColors.error),
                label: const Text('Sign Out',
                    style: TextStyle(
                        color: AppColors.error, fontWeight: FontWeight.w600)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: AppColors.error, width: 1.5),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String title) => Text(
        title,
        style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.textMedium,
            letterSpacing: 0.5),
      );

  Widget _menuTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: CustomCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textMedium)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textLight, size: 20),
          ],
        ),
      ),
    );
  }
}
