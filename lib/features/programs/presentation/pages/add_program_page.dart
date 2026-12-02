import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:institution_account/core/widgets/primary_textfield.dart';

import '../../../../app/app_colors.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../models/program_model.dart';
import '../../providers/program_provider.dart';
import '../../providers/program_repository_provider.dart';

class AddProgramPage extends ConsumerStatefulWidget {
  final ProgramModel? program;

  const AddProgramPage({
    super.key,
    this.program,
  });

  bool get isEditing => program != null;

  @override
  ConsumerState<AddProgramPage> createState() => _AddProgramPageState();
}

class _AddProgramPageState extends ConsumerState<AddProgramPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  bool _showOnHome = true;
  bool _isCompleted = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    if (widget.program != null) {
      _nameController.text = widget.program!.name;
      _descriptionController.text = widget.program!.description;
      _showOnHome = widget.program!.showOnHome;
      _isCompleted = widget.program!.isCompleted;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveProgram() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;

      if (widget.isEditing) {
        await ref.read(programRepositoryProvider).updateProgram(
              institutionId: uid,
              program: ProgramModel(
                id: widget.program!.id,
                name: _nameController.text.trim(),
                description: _descriptionController.text.trim(),
                income: widget.program!.income,
                expense: widget.program!.expense,
                offer: widget.program!.offer,
                showOnHome: _showOnHome,
                isCompleted: _isCompleted,
                createdAt: widget.program!.createdAt,
                updatedAt: DateTime.now(),
              ),
            );
      } else {
        await ref.read(programRepositoryProvider).addProgram(
              institutionId: uid,
              name: _nameController.text.trim(),
              description: _descriptionController.text.trim(),
              showOnHome: _showOnHome,
            );
      }

      ref.invalidate(programProvider);

      if (!mounted) return;

      context.pop();
    } on FirebaseException catch (e) {
      if (!mounted) return;

      String message;

      switch (e.code) {
        case 'unavailable':
          message = "No internet connection. Please try again.";
          break;

        case 'permission-denied':
          message = "You don't have permission to do this.";
          break;

        default:
          message = e.message ?? "Something went wrong.";
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Something went wrong."),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? "Edit Program" : "Add Program"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: AppColors.ledgerGradient,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.folder_copy_rounded,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.isEditing ? "Edit Program" : "Create Program",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            widget.isEditing
                                ? "Update your program ledger details."
                                : "Create a ledger to track വരവ് & ചെലവ്.",
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    PrimaryTextField(
                      controller: _nameController,
                      label: "Program Name",
                      hint: "Enter program name",
                      prefixIcon: Icons.folder_outlined,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Program name is required";
                        }

                        if (value.trim().length < 3) {
                          return "Minimum 3 characters";
                        }

                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    PrimaryTextField(
                      controller: _descriptionController,
                      label: "Description",
                      hint: "Optional description",
                      prefixIcon: Icons.notes_rounded,
                      maxLines: 4,
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: AppColors.primary,
                      title: const Text(
                        "Show on Home Screen",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14.5,
                        ),
                      ),
                      subtitle: const Text(
                        "Unselected programs are still visible in All Programs",
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      value: _showOnHome,
                      onChanged: (value) {
                        setState(() => _showOnHome = value);
                      },
                    ),
                    if (widget.isEditing)
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        activeThumbColor: AppColors.success,
                        title: const Text(
                          "Mark as Completed",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14.5,
                          ),
                        ),
                        subtitle: const Text(
                          "Completed programs move to the Completed tab in All Programs",
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        value: _isCompleted,
                        onChanged: (value) {
                          setState(() => _isCompleted = value);
                        },
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                text: widget.isEditing ? "Update Program" : "Save Program",
                icon: widget.isEditing ? Icons.edit_rounded : Icons.save_rounded,
                isLoading: _isSaving,
                onPressed: _saveProgram,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
