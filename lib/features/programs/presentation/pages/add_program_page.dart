import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:institution_account/core/widgets/primary_textfield.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../app/app_colors.dart';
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
  ConsumerState<AddProgramPage> createState() =>
      _AddProgramPageState();
}

class _AddProgramPageState
    extends ConsumerState<AddProgramPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _descriptionController =
      TextEditingController();

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    if (widget.program != null) {
      _nameController.text = widget.program!.name;
      _descriptionController.text =
          widget.program!.description;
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
      final uid =
          FirebaseAuth.instance.currentUser!.uid;

      if (widget.isEditing) {
        await ref
            .read(programRepositoryProvider)
            .updateProgram(
              institutionId: uid,
              program: ProgramModel(
                id: widget.program!.id,
                name: _nameController.text.trim(),
                description:
                    _descriptionController.text.trim(),
                income: widget.program!.income,
                expense: widget.program!.expense,
                offer: widget.program!.offer,
                createdAt: widget.program!.createdAt,
                updatedAt: DateTime.now(),
              ),
            );
      } else {
        await ref
            .read(programRepositoryProvider)
            .addProgram(
              institutionId: uid,
              name: _nameController.text.trim(),
              description:
                  _descriptionController.text.trim(),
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
          message =
              "No internet connection. Please try again.";
          break;

        case 'permission-denied':
          message =
              "You don't have permission to do this.";
          break;

        default:
          message =
              e.message ?? "Something went wrong.";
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
        title: Text(
          widget.isEditing
              ? "Edit Program"
              : "Add Program",
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Form(
          key: _formKey,

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: .04,
                      ),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),

                child: Row(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: AppColors.primary
                            .withValues(alpha: .10),
                        borderRadius:
                            BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.folder_copy_rounded,
                        color: AppColors.primary,
                      ),
                    ),

                    const SizedBox(width: 16),

                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.isEditing
                                ? "Edit Program"
                                : "Create Program",
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 4),

                          Text(
                            widget.isEditing
                                ? "Update your program details."
                                : "Create a program to track income and expenses.",
                            style: TextStyle(
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              Container(
                padding:
                    const EdgeInsets.all(20),

                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: .04,
                      ),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),

                child: Column(
                  children: [
                    PrimaryTextField(
                      controller:
                          _nameController,
                      label: "Program Name",
                      hint:
                          "Enter program name",
                      prefixIcon:
                          Icons.folder_outlined,
                      validator: (value) {
                        if (value == null ||
                            value
                                .trim()
                                .isEmpty) {
                          return "Program name is required";
                        }

                        if (value
                                .trim()
                                .length <
                            3) {
                          return "Minimum 3 characters";
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    PrimaryTextField(
                      controller:
                          _descriptionController,
                      label: "Description",
                      hint:
                          "Optional description",
                      prefixIcon:
                          Icons.notes_rounded,
                      maxLines: 4,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              PrimaryButton(
                text: widget.isEditing
                    ? "Update Program"
                    : "Save Program",
                icon: widget.isEditing
                    ? Icons.edit_rounded
                    : Icons.save_rounded,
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