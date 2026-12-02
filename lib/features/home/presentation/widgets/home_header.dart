import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_colors.dart';
import '../../../../core/services/local_user_service.dart';
import '../../../../core/services/saved_accounts_service.dart';
import '../../../authentication/providers/current_user_provider.dart';
import '../../../institution/providers/institution_provider.dart';
import 'account_switcher_sheet.dart';

class HomeHeader extends ConsumerStatefulWidget {
  const HomeHeader({super.key});

  @override
  ConsumerState<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends ConsumerState<HomeHeader> {
  String _deviceUser = '';
  String _lastSyncedKey = '';

  @override
  void initState() {
    super.initState();
    _loadDeviceUser();
  }

  Future<void> _loadDeviceUser() async {
    final name = await LocalUserService().getName();

    if (!mounted) return;

    setState(() {
      _deviceUser = name ?? '';
    });
  }

  void _syncSavedAccount({
    required String uid,
    required String name,
    required String email,
    required String logoUrl,
  }) {
    final key = '$uid|$name|$email|$logoUrl';
    if (key == _lastSyncedKey || email.isEmpty) return;
    _lastSyncedKey = key;

    SavedAccountsService().upsertAccount(
      SavedAccount(
        uid: uid,
        name: name,
        email: email,
        logoUrl: logoUrl,
      ),
    );
  }

  void _openAccountSwitcher() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => const AccountSwitcherSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final institutionAsync = ref.watch(institutionProvider);
    final authUser = ref.watch(currentUserProvider);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMini = screenWidth < 360;
    final hPad = isMini ? 14.0 : 20.0;

    return institutionAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(20),
        child: LinearProgressIndicator(minHeight: 3),
      ),
      error: (_, _) => const SizedBox(),
      data: (institution) {
        final effectiveEmail = institution.email.isNotEmpty
            ? institution.email
            : (authUser?.email ?? '');
        final effectiveUid = institution.id.isNotEmpty
            ? institution.id
            : (authUser?.uid ?? '');

        if (effectiveUid.isNotEmpty && effectiveEmail.isNotEmpty) {
          _syncSavedAccount(
            uid: effectiveUid,
            name: institution.name,
            email: effectiveEmail,
            logoUrl: institution.logoUrl,
          );
        }

        return Padding(
          padding: EdgeInsets.fromLTRB(hPad, 14, hPad, 6),
          child: Row(
            children: [
              Builder(
                builder: (context) {
                  return _HeaderIconButton(
                    icon: Icons.menu_rounded,
                    tooltip: "Menu",
                    size: isMini ? 36 : 40,
                    onTap: () => Scaffold.of(context).openDrawer(),
                  );
                },
              ),

              SizedBox(width: isMini ? 8 : 12),

              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: _openAccountSwitcher,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 2,
                      horizontal: 2,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: isMini ? 38 : 44,
                          height: isMini ? 38 : 44,
                          decoration: BoxDecoration(
                            gradient: institution.logoUrl.isEmpty
                                ? const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      AppColors.primary,
                                      AppColors.accentRed,
                                    ],
                                  )
                                : null,
                            color: institution.logoUrl.isNotEmpty
                                ? Colors.white
                                : null,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: institution.logoUrl.isNotEmpty
                              ? Image.network(
                                  institution.logoUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => const Icon(
                                    Icons.account_balance_rounded,
                                    color: AppColors.primary,
                                    size: 20,
                                  ),
                                )
                              : Icon(
                                  Icons.account_balance_rounded,
                                  color: Colors.white,
                                  size: isMini ? 19 : 22,
                                ),
                        ),
                        SizedBox(width: isMini ? 8 : 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      institution.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: isMini ? 15 : 17,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  const Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    size: 18,
                                    color: AppColors.primary,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              InkWell(
                                borderRadius: BorderRadius.circular(6),
                                onTap: () async {
                                  await context.push('/device-user');
                                  _loadDeviceUser();
                                },
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: const BoxDecoration(
                                        color: AppColors.success,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Flexible(
                                      child: Text(
                                        _deviceUser.isEmpty
                                            ? "Set operator name"
                                            : "Welcome, $_deviceUser",
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: isMini ? 11.5 : 12.5,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              if (!isMini) ...[
                const SizedBox(width: 8),
                _HeaderIconButton(
                  icon: Icons.swap_horiz_rounded,
                  tooltip: "Switch Account",
                  onTap: _openAccountSwitcher,
                ),
              ],

              SizedBox(width: isMini ? 6 : 8),

              _HeaderIconButton(
                icon: Icons.settings_outlined,
                tooltip: "Institution Settings",
                size: isMini ? 36 : 40,
                onTap: () => context.push('/institution-settings'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final double size;

  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Icon(icon, size: size * 0.5, color: AppColors.textPrimary),
          ),
        ),
      ),
    );
  }
}
