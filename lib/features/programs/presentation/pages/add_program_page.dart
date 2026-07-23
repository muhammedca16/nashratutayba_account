import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:institution_account/features/programs/providers/program_provider.dart';
import 'package:institution_account/features/programs/providers/program_repository_provider.dart';


class AddProgramPage extends ConsumerStatefulWidget {
  const AddProgramPage({super.key});

  @override
  @override
ConsumerState<AddProgramPage> createState() => _AddProgramPageState();
}

class _AddProgramPageState extends ConsumerState<AddProgramPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Program"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Form(
          key: _formKey,

          child: Column(
            children: [

              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: "Program Name",
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Enter program name";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: "Description",
                ),
                maxLines: 3,
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
  if (!_formKey.currentState!.validate()) return;

  try {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    await ref.read(programRepositoryProvider).addProgram(
      institutionId: uid,
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
    );

    ref.invalidate(programProvider);

    if (!mounted) return;

    context.pop();
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(e.toString()),
      ),
    );
  }
},
                  child: const Text("Save Program"),
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }
}