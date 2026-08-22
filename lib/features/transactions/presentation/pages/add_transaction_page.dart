import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/services/local_user_service.dart';
import '../../../../models/transaction_model.dart';
import '../../models/transaction_type.dart';
import '../../providers/transaction_repository_provider.dart';

class AddTransactionPage extends ConsumerStatefulWidget {
  final String programId;
  final String programName;
  final TransactionType type;
  final TransactionModel? transaction;

  const AddTransactionPage({
    super.key,
    required this.programId,
    required this.programName,
    required this.type,
    this.transaction,
  });

  @override
  ConsumerState<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends ConsumerState<AddTransactionPage> {
  final _formKey = GlobalKey<FormState>();

  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();

  late TransactionType _selectedType;

  DateTime _transactionDate = DateTime.now();

  bool _isSaving = false;

  bool get isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();

    _selectedType = widget.transaction?.type ?? widget.type;

    if (widget.transaction != null) {
      _amountController.text = widget.transaction!.amount.toString();

      _descriptionController.text = widget.transaction!.reason;

      _transactionDate = widget.transaction!.transactionDate;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();

    super.dispose();
  }

  Future<void> _pickTransactionDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _transactionDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked == null) return;

    setState(() {
      _transactionDate = picked;
    });
  }

  Future<void> _saveTransaction() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final institutionId = FirebaseAuth.instance.currentUser!.uid;

      final localUserName = await LocalUserService().getName();

      final addedByName = localUserName ?? "Unknown";

      if (isEditing) {
        final updatedTransaction = TransactionModel(
          id: widget.transaction!.id,

          amount: double.parse(_amountController.text.trim()),

          reason: _descriptionController.text.trim(),

          transactionDate: _transactionDate,

          addedByName: widget.transaction!.addedByName,

          institutionId: widget.transaction!.institutionId,

          type: _selectedType,

          programId: widget.transaction!.programId,

          programName: widget.transaction!.programName,
        );

        await ref
            .read(transactionRepositoryProvider)
            .updateTransaction(
              institutionId: institutionId,

              programId: widget.programId,

              oldTransaction: widget.transaction!,

              newTransaction: updatedTransaction,
            );
      } else {
        final newTransaction = TransactionModel(
          id: '',

          amount: double.parse(_amountController.text.trim()),

          reason: _descriptionController.text.trim(),

          transactionDate: _transactionDate,

          addedByName: addedByName,

          institutionId: institutionId,

          type: _selectedType,

          programId: widget.programId,

          programName: widget.programName,
        );

        await ref
            .read(transactionRepositoryProvider)
            .addTransaction(
              institutionId: institutionId,

              programId: widget.programId,

              transaction: newTransaction,
            );
      }

      if (!mounted) return;

      context.pop();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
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
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Text(isEditing ? "Edit Transaction" : "New Transaction"),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Form(
          key: _formKey,

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .04),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.account_balance_wallet_outlined,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),

                    const SizedBox(width: 20),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Program",
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          Text(
                            widget.programName,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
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
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: SegmentedButton<TransactionType>(
                  showSelectedIcon: false,
                  style: ButtonStyle(
                    shape: WidgetStatePropertyAll(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                  segments: const [
                    ButtonSegment(
                      value: TransactionType.income,
                      icon: Icon(Icons.south_rounded),
                      label: Text("Income"),
                    ),
                    ButtonSegment(
                      value: TransactionType.expense,
                      icon: Icon(Icons.north_rounded),
                      label: Text("Expense"),
                    ),
                    ButtonSegment(
                      value: TransactionType.offer,
                      icon: Icon(Icons.north_rounded),
                      label: Text("Offer"),
                    ),
                  ],
                  selected: {_selectedType},
                  onSelectionChanged: (value) {
                    setState(() {
                      _selectedType = value.first;
                    });
                  },
                ),
              ),

              const SizedBox(height: 20),

              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .04),
                      blurRadius: 16,
                    ),
                  ],
                ),
                child: ListTile(
                  leading: const Icon(Icons.event_outlined),
                  title: const Text("Transaction Date"),
                  subtitle: Text(
                    DateFormat("dd MMM yyyy").format(_transactionDate),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _pickTransactionDate,
                ),
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: _amountController,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  prefixText: "₹ ",
                  labelText: "Amount",
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: "Reason",
                  hintText: "Why was this transaction made?",
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                height: 56,
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _isSaving ? null : _saveTransaction,
                  icon: Icon(
                    isEditing
                        ? Icons.save_outlined
                        : Icons.check_circle_outline,
                  ),
                  label: _isSaving
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          isEditing ? "Update Transaction" : "Save Transaction",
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
