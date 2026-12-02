import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_colors.dart';
import '../../../authentication/providers/auth_controller.dart';
import '../../../institution/providers/institution_provider.dart';
import 'account_switcher_sheet.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final institutionAsync = ref.watch(institutionProvider);
    final institutionName = institutionAsync.maybeWhen(
      data: (inst) => inst.name,
      orElse: () => 'Institution Account',
    );
    final institutionEmail = institutionAsync.maybeWhen(
      data: (inst) => inst.email,
      orElse: () => '',
    );

    return Drawer(
      backgroundColor: AppColors.surface,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.of(context).padding.top + 24,
              20,
              22,
            ),
            decoration: const BoxDecoration(
              gradient: AppColors.ledgerGradient,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.22),
                    ),
                  ),
                  child: const Icon(
                    Icons.account_balance_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  institutionName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (institutionEmail.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    institutionEmail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              children: [
                _DrawerTile(
                  icon: Icons.dashboard_rounded,
                  title: "Dashboard",
                  color: AppColors.primary,
                  onTap: () => context.pop(),
                ),
                _DrawerTile(
                  icon: Icons.swap_horiz_rounded,
                  title: "Switch Account",
                  color: AppColors.accentRed,
                  onTap: () {
                    context.pop();
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => const AccountSwitcherSheet(),
                    );
                  },
                ),
                _DrawerTile(
                  icon: Icons.folder_copy_outlined,
                  title: "All Programs",
                  color: AppColors.primary,
                  onTap: () {
                    context.pop();
                    context.push('/programs');
                  },
                ),
                _DrawerTile(
                  icon: Icons.people_outline_rounded,
                  title: "Users",
                  color: AppColors.accentRed,
                  onTap: () {
                    context.pop();
                    context.push('/users');
                  },
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Divider(),
                ),
                _DrawerTile(
                  icon: Icons.badge_outlined,
                  title: "Device User Name",
                  color: AppColors.textSecondary,
                  onTap: () {
                    context.pop();
                    context.push('/device-user');
                  },
                ),
                _DrawerTile(
                  icon: Icons.settings_outlined,
                  title: "Institution Settings",
                  color: AppColors.textSecondary,
                  onTap: () {
                    context.pop();
                    context.push('/institution-settings');
                  },
                ),
              ],
            ),
          ),

          Padding(
            padding: EdgeInsets.fromLTRB(
              12,
              8,
              12,
              MediaQuery.of(context).padding.bottom + 14,
            ),
            child: _DrawerTile(
              icon: Icons.logout_rounded,
              title: "Sign Out",
              color: AppColors.danger,
              onTap: () async {
                final navigator = Navigator.of(context);
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text("Sign Out"),
                    content: const Text("Are you sure you want to sign out?"),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text("Cancel"),
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.danger,
                          minimumSize: const Size(90, 42),
                        ),
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text("Sign Out"),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  navigator.pop();
                  await ref.read(authControllerProvider.notifier).signOut();
                  if (context.mounted) {
                    context.go('/');
                  }
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  const _DrawerTile({
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      onTap: onTap,
    );
  }
}
