import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:institution_account/app/app_colors.dart';
import 'package:institution_account/features/home/presentation/widgets/app_drawer.dart';
import 'package:institution_account/features/home/presentation/widgets/dashboard_summary_card.dart';
import 'package:institution_account/features/home/presentation/widgets/home_header.dart';
import 'package:institution_account/features/home/presentation/widgets/program_card.dart';
import 'package:institution_account/features/home/presentation/widgets/program_sort_button.dart';
import 'package:institution_account/features/home/presentation/widgets/select_home_programs_sheet.dart';
import 'package:institution_account/features/programs/providers/sorted_program_provider.dart';
import 'package:institution_account/models/program_model.dart';

import '../../../../core/services/local_user_service.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _searchController = TextEditingController();
  bool _checkedUser = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkDeviceUser();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _checkDeviceUser() async {
    if (_checkedUser) return;

    _checkedUser = true;

    final name = await LocalUserService().getName();

    if (name == null || name.isEmpty) {
      if (!mounted) return;

      context.push('/device-user');
    }
  }

  void _openSelectProgramsSheet(List<ProgramModel> programs) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => SelectHomeProgramsSheet(programs: programs),
    );
  }

  @override
  Widget build(BuildContext context) {
    final programsAsync = ref.watch(sortedProgramsProvider);
    final allPrograms = programsAsync.value ?? [];
    final activePrograms = allPrograms.where((p) => !p.isCompleted).toList();
    final isMini = MediaQuery.sizeOf(context).width < 360;
    final hPad = isMini ? 14.0 : 20.0;

    return Scaffold(
      drawer: const AppDrawer(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/add-program'),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          "New Program",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(
              child: HomeHeader(),
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: 10),
            ),
            const SliverToBoxAdapter(
              child: DashboardSummaryCard(),
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: 20),
            ),

            // Programs Section Header (Wrap avoids overflow on narrow Fold screens)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: hPad),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => context.push('/programs'),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            "Programs",
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              activePrograms.isEmpty
                                  ? "All"
                                  : "All (${activePrograms.length})",
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (activePrograms.isNotEmpty) ...[
                          InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () =>
                                _openSelectProgramsSheet(activePrograms),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.checklist_rounded,
                                    size: 16,
                                    color: AppColors.accentRed,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    "Select",
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        const ProgramSortButton(),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(
              child: SizedBox(height: 12),
            ),

            // Live Program Search Field
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: hPad),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value.trim().toLowerCase();
                    });
                  },
                  decoration: InputDecoration(
                    hintText: "Search selected programs...",
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.textSecondary,
                    ),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, size: 20),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                          )
                        : null,
                  ),
                ),
              ),
            ),

            const SliverToBoxAdapter(
              child: SizedBox(height: 14),
            ),

            // Selected Home Programs Ledger List
            programsAsync.when(
              loading: () => const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(e.toString()),
                ),
              ),
              data: (programs) {
                final uncompletedPrograms =
                    programs.where((p) => !p.isCompleted).toList();
                final homePrograms =
                    uncompletedPrograms.where((p) => p.showOnHome).toList();
                final filtered = _searchQuery.isEmpty
                    ? homePrograms
                    : homePrograms.where((p) {
                        return p.name.toLowerCase().contains(_searchQuery) ||
                            p.description.toLowerCase().contains(_searchQuery);
                      }).toList();

                if (programs.isEmpty) {
                  return const SliverToBoxAdapter(
                    child: _EmptyHomeProgramsCard(
                      icon: Icons.account_balance_wallet_outlined,
                      title: "No programs yet",
                      subtitle:
                          "Create your first program to start tracking വരവ് & ചെലവ്.",
                    ),
                  );
                }

                if (homePrograms.isEmpty) {
                  return SliverToBoxAdapter(
                    child: _EmptyHomeProgramsCard(
                      icon: Icons.checklist_rounded,
                      title: "No programs selected for Home",
                      subtitle: uncompletedPrograms.isEmpty
                          ? "All your programs are in Completed. View them in All Programs."
                          : "Select the programs you want on Home, or view all ${uncompletedPrograms.length} active programs in All Programs.",
                      primaryActionLabel: uncompletedPrograms.isEmpty
                          ? "All Programs"
                          : "Select Programs",
                      onPrimaryAction: uncompletedPrograms.isEmpty
                          ? () => context.push('/programs')
                          : () =>
                              _openSelectProgramsSheet(uncompletedPrograms),
                      secondaryActionLabel:
                          uncompletedPrograms.isEmpty ? null : "All Programs",
                      onSecondaryAction: uncompletedPrograms.isEmpty
                          ? null
                          : () => context.push('/programs'),
                    ),
                  );
                }

                if (filtered.isEmpty) {
                  return const SliverToBoxAdapter(
                    child: _EmptyHomeProgramsCard(
                      icon: Icons.search_off_rounded,
                      title: "No matching programs",
                      subtitle: "Try a different keyword or clear the search.",
                    ),
                  );
                }

                return SliverPadding(
                  padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 96),
                  sliver: SliverList.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      return ProgramCard(program: filtered[index]);
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyHomeProgramsCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? primaryActionLabel;
  final VoidCallback? onPrimaryAction;
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;

  const _EmptyHomeProgramsCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.primaryActionLabel,
    this.onPrimaryAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
  });

  @override
  Widget build(BuildContext context) {
    final isMini = MediaQuery.sizeOf(context).width < 360;
    final hPad = isMini ? 14.0 : 20.0;

    return Padding(
      padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 96),
      child: Container(
        padding: EdgeInsets.all(isMini ? 18 : 24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: AppColors.primary, size: 26),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
                color: AppColors.textSecondary,
              ),
            ),
            if (primaryActionLabel != null && onPrimaryAction != null) ...[
              const SizedBox(height: 18),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 42),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    onPressed: onPrimaryAction,
                    child: Text(primaryActionLabel!),
                  ),
                  if (secondaryActionLabel != null &&
                      onSecondaryAction != null)
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 42),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: onSecondaryAction,
                      child: Text(secondaryActionLabel!),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
