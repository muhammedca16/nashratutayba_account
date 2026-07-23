import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../models/transaction_model.dart';
import '../../models/transaction_type.dart';
import '../../providers/transaction_repository_provider.dart';

class AddTransactionPage extends ConsumerStatefulWidget {
  final String programId;
  final TransactionType type;
  final TransactionModel? transaction;

  const AddTransactionPage({
    super.key,
    required this.programId,
    required this.type, this.transaction,
  });

  @override
  ConsumerState<AddTransactionPage> createState() =>
      _AddTransactionPageState();
}

class _AddTransactionPageState
    extends ConsumerState<AddTransactionPage> {
  final _formKey = GlobalKey<FormState>();

  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();

  bool _isSaving = false;

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveTransaction() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;

      await ref.read(transactionRepositoryProvider).addTransaction(
            institutionId: uid,
            programId: widget.programId,
            transaction: TransactionModel(
              id: '',
              amount: double.parse(_amountController.text.trim()),
              reason: _descriptionController.text.trim(),
              dateTime: DateTime.now(),
              addedBy: uid,
              type: widget.type,
            ),
          );

      if (!mounted) return;

      context.pop();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isIncome = widget.type == TransactionType.income;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isIncome ? "Add Income" : "Add Expense",
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: "Amount",
                  prefixText: "₹ ",
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Enter amount";
                  }

                  if (double.tryParse(value) == null) {
                    return "Invalid amount";
                  }

                  return null;
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: "Reason",
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveTransaction,
                  child: _isSaving
                      ? const CircularProgressIndicator()
                      : Text(
                          isIncome
                              ? "Save Income"
                              : "Save Expense",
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