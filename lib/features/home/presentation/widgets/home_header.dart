import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_colors.dart';
import '../../../../core/services/local_user_service.dart';
import '../../../institution/providers/institution_provider.dart';

class HomeHeader extends ConsumerStatefulWidget {
  const HomeHeader({super.key});

  @override
  ConsumerState<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends ConsumerState<HomeHeader> {
  String _deviceUser = '';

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

  @override
  Widget build(BuildContext context) {
    final institution = ref.watch(institutionProvider);

    return institution.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(24),
        child: LinearProgressIndicator(),
      ),
      error: (_, __) => const SizedBox(),
      data: (institution) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
          child: Column(
            children: [
              Row(
                children: [
                  Builder(
                    builder: (context) {
                      return InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          Scaffold.of(context).openDrawer();
                        },
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.menu_rounded, size: 22),
                        ),
                      );
                    },
                  ),

                  const Spacer(),

                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      context.push('/institution-settings');
                    },
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.settings_outlined, size: 22),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: .10),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(
                      Icons.account_balance,
                      color: AppColors.primary,
                      size: 28,
                    ),
                  ),

                  const SizedBox(width: 16),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          institution.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          _deviceUser.isEmpty
                              ? "Welcome"
                              : "Welcome, $_deviceUser",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
