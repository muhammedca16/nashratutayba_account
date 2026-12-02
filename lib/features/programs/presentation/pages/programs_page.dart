import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_colors.dart';
import '../../../../models/program_model.dart';
import '../../../home/presentation/widgets/program_card.dart';
import '../../providers/program_provider.dart';
import '../../providers/program_repository_provider.dart';

enum _ProgramsTabFilter { all, onHome, others, completed }

class ProgramsPage extends ConsumerStatefulWidget {
  const ProgramsPage({super.key});

  @override
  ConsumerState<ProgramsPage> createState() => _ProgramsPageState();
}

class _ProgramsPageState extends ConsumerState<ProgramsPage> {
  final _searchController = TextEditingController();
  String _search = '';
  _ProgramsTabFilter _tabFilter = _ProgramsTabFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _toggleHome(ProgramModel program) async {
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      await ref.read(programRepositoryProvider).setShowOnHome(
            institutionId: uid,
            programId: program.id,
            showOnHome: !program.showOnHome,
          );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> _toggleComplete(ProgramModel program) async {
    final nextCompleted = !program.isCompleted;
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      await ref.read(programRepositoryProvider).setCompleted(
            institutionId: uid,
            programId: program.id,
            isCompleted: nextCompleted,
          );

      if (!mounted) return;

      final messenger = ScaffoldMessenger.of(context);
      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 3),
          persist: false,
          content: Text(
            nextCompleted
                ? '"${program.name}" moved to Completed'
                : '"${program.name}" reopened',
          ),
          action: nextCompleted
              ? SnackBarAction(
                  label: 'View Completed',
                  onPressed: () {
                    messenger.hideCurrentSnackBar();
                    setState(() {
                      _tabFilter = _ProgramsTabFilter.completed;
                    });
                  },
                )
              : null,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final programsAsync = ref.watch(programProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("All Programs"),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton.filledTonal(
              tooltip: "Add Program",
              style: IconButton.styleFrom(
                backgroundColor: AppColors.primaryLight,
                foregroundColor: AppColors.primary,
              ),
              onPressed: () => context.push('/add-program'),
              icon: const Icon(Icons.add_rounded),
            ),
          ),
        ],
      ),
      body: programsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (programs) {
          final activePrograms =
              programs.where((p) => !p.isCompleted).toList();
          final completedPrograms =
              programs.where((p) => p.isCompleted).toList();
          final onHomeCount =
              activePrograms.where((p) => p.showOnHome).length;
          final othersCount = activePrograms.length - onHomeCount;

          final filtered = programs.where((program) {
            final matchesTab = switch (_tabFilter) {
              _ProgramsTabFilter.all => !program.isCompleted,
              _ProgramsTabFilter.onHome =>
                !program.isCompleted && program.showOnHome,
              _ProgramsTabFilter.others =>
                !program.isCompleted && !program.showOnHome,
              _ProgramsTabFilter.completed => program.isCompleted,
            };

            final matchesSearch = _search.isEmpty ||
                program.name.toLowerCase().contains(_search) ||
                program.description.toLowerCase().contains(_search);

            return matchesTab && matchesSearch;
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: _tabFilter == _ProgramsTabFilter.completed
                        ? "Search completed programs..."
                        : "Search program...",
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.textSecondary,
                    ),
                    suffixIcon: _search.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, size: 20),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _search = '');
                            },
                          )
                        : null,
                  ),
                  onChanged: (value) {
                    setState(() {
                      _search = value.trim().toLowerCase();
                    });
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _TabChip(
                        label: "All (${activePrograms.length})",
                        selected: _tabFilter == _ProgramsTabFilter.all,
                        selectedColor: AppColors.ledgerSlate,
                        onTap: () => setState(
                          () => _tabFilter = _ProgramsTabFilter.all,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _TabChip(
                        label: "On Home ($onHomeCount)",
                        selected: _tabFilter == _ProgramsTabFilter.onHome,
                        selectedColor: AppColors.primary,
                        onTap: () => setState(
                          () => _tabFilter = _ProgramsTabFilter.onHome,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _TabChip(
                        label: "Others ($othersCount)",
                        selected: _tabFilter == _ProgramsTabFilter.others,
                        selectedColor: AppColors.accentRed,
                        onTap: () => setState(
                          () => _tabFilter = _ProgramsTabFilter.others,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _TabChip(
                        label: "Completed (${completedPrograms.length})",
                        selected: _tabFilter == _ProgramsTabFilter.completed,
                        selectedColor: AppColors.success,
                        onTap: () => setState(
                          () => _tabFilter = _ProgramsTabFilter.completed,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          _tabFilter == _ProgramsTabFilter.completed
                              ? "No completed programs yet"
                              : "No programs found",
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 15,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final program = filtered[index];
                          return ProgramCard(
                            program: program,
                            onToggleHome: program.isCompleted
                                ? null
                                : () => _toggleHome(program),
                            onToggleComplete: () => _toggleComplete(program),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TabChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color selectedColor;
  final VoidCallback onTap;

  const _TabChip({
    required this.label,
    required this.selected,
    required this.selectedColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.white : AppColors.textPrimary,
          fontWeight: FontWeight.w600,
          fontSize: 12.5,
        ),
      ),
      selected: selected,
      showCheckmark: false,
      selectedColor: selectedColor,
      backgroundColor: AppColors.surface,
      side: BorderSide(color: selected ? selectedColor : AppColors.border),
      onSelected: (_) => onTap(),
    );
  }
}
