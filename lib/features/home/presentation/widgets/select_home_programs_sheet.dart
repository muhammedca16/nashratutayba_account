import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/app_colors.dart';
import '../../../../models/program_model.dart';
import '../../../programs/providers/program_repository_provider.dart';

class SelectHomeProgramsSheet extends ConsumerStatefulWidget {
  final List<ProgramModel> programs;

  const SelectHomeProgramsSheet({
    super.key,
    required this.programs,
  });

  @override
  ConsumerState<SelectHomeProgramsSheet> createState() =>
      _SelectHomeProgramsSheetState();
}

class _SelectHomeProgramsSheetState
    extends ConsumerState<SelectHomeProgramsSheet> {
  final _searchController = TextEditingController();
  late final Map<String, bool> _selection;
  String _query = '';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selection = {
      for (final p in widget.programs) p.id: p.showOnHome,
    };
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int get _selectedCount => _selection.values.where((v) => v).length;

  Future<void> _saveSelection() async {
    setState(() => _saving = true);

    try {
      final changes = <String, bool>{};
      for (final program in widget.programs) {
        final nextValue = _selection[program.id] ?? false;
        if (nextValue != program.showOnHome) {
          changes[program.id] = nextValue;
        }
      }

      if (changes.isNotEmpty) {
        final uid = FirebaseAuth.instance.currentUser!.uid;
        await ref.read(programRepositoryProvider).updateHomeProgramsSelection(
              institutionId: uid,
              changes: changes,
            );
      }

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _query.isEmpty
        ? widget.programs
        : widget.programs
            .where((p) => p.name.toLowerCase().contains(_query))
            .toList();

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.78,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 16, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Select Home Programs",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "$_selectedCount of ${widget.programs.length} selected for Home",
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: _saving
                          ? null
                          : () {
                              final allSelected =
                                  _selectedCount == widget.programs.length;
                              setState(() {
                                for (final p in widget.programs) {
                                  _selection[p.id] = !allSelected;
                                }
                              });
                            },
                      child: Text(
                        _selectedCount == widget.programs.length
                            ? "Clear All"
                            : "Select All",
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() => _query = value.trim().toLowerCase());
                  },
                  decoration: InputDecoration(
                    hintText: "Filter programs...",
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.textSecondary,
                    ),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          )
                        : null,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Flexible(
                child: filtered.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(28),
                        child: Text(
                          "No matching programs",
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final program = filtered[index];
                          final isSelected = _selection[program.id] ?? false;
                          final isPositive = program.balance >= 0;

                          return Material(
                            color: isSelected
                                ? AppColors.primaryLight.withValues(alpha: 0.45)
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(14),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: _saving
                                  ? null
                                  : () {
                                      setState(() {
                                        _selection[program.id] = !isSelected;
                                      });
                                    },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.border,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Checkbox(
                                      value: isSelected,
                                      activeColor: AppColors.primary,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      onChanged: _saving
                                          ? null
                                          : (val) {
                                              setState(() {
                                                _selection[program.id] =
                                                    val ?? false;
                                              });
                                            },
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            program.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                          if (program.description.isNotEmpty)
                                            Text(
                                              program.description,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      "₹${program.balance.toStringAsFixed(0)}",
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: isPositive
                                            ? AppColors.success
                                            : AppColors.danger,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: _saving ? null : _saveSelection,
                    icon: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check_rounded),
                    label: Text(_saving ? "Saving..." : "Save Selection"),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

