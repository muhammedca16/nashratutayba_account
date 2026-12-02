import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../../app/app_colors.dart';
import '../../../../core/services/local_user_service.dart';
import '../../../../models/transaction_model.dart';
import '../../models/transaction_type.dart';
import '../../providers/transaction_repository_provider.dart';
import 'receipt_viewer_page.dart';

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

  Uint8List? _selectedReceiptBytes;
  Uint8List? _loadedExistingReceiptBytes;
  String _existingReceiptUrl = '';
  bool _loadingExistingReceipt = false;
  bool _removedExistingReceipt = false;

  bool _isSaving = false;

  bool get isEditing => widget.transaction != null;

  Uint8List? get _previewBytes =>
      _selectedReceiptBytes ?? _loadedExistingReceiptBytes;

  bool get _hasReceipt =>
      !_removedExistingReceipt &&
      (_previewBytes != null ||
          _existingReceiptUrl.isNotEmpty ||
          (widget.transaction?.hasReceipt ?? false));

  @override
  void initState() {
    super.initState();

    _selectedType = widget.transaction?.type ?? widget.type;

    if (widget.transaction != null) {
      _amountController.text = widget.transaction!.amount.toString();
      _descriptionController.text = widget.transaction!.reason;
      _transactionDate = widget.transaction!.transactionDate;
      _existingReceiptUrl = widget.transaction!.receiptUrl;

      if (widget.transaction!.hasReceipt && _existingReceiptUrl.isEmpty) {
        _loadExistingReceipt();
      }
    }
  }

  Future<void> _loadExistingReceipt() async {
    setState(() => _loadingExistingReceipt = true);
    try {
      final bytes = await ref.read(transactionRepositoryProvider).getReceiptBytes(
            institutionId: widget.transaction!.institutionId,
            programId: widget.transaction!.programId,
            transactionId: widget.transaction!.id,
          );
      if (!mounted) return;
      setState(() {
        _loadedExistingReceiptBytes = bytes;
        _loadingExistingReceipt = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingExistingReceipt = false);
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Color get _activeColor => switch (_selectedType) {
        TransactionType.income => AppColors.success,
        TransactionType.expense => AppColors.danger,
        TransactionType.offer => AppColors.warning,
      };

  Color get _activeBgColor => switch (_selectedType) {
        TransactionType.income => AppColors.successLight,
        TransactionType.expense => AppColors.dangerLight,
        TransactionType.offer => AppColors.warningLight,
      };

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

  Future<void> _pickReceipt(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final xFile = await picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 55,
      );

      if (xFile == null) return;

      final bytes = await xFile.readAsBytes();
      if (!mounted) return;

      if (bytes.lengthInBytes > 650000) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Selected photo is too large. Please pick a smaller image.',
            ),
          ),
        );
        return;
      }

      setState(() {
        _selectedReceiptBytes = bytes;
        _removedExistingReceipt = false;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to pick receipt: $e')),
      );
    }
  }

  void _openReceiptPreview() {
    if (!_hasReceipt) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => ReceiptViewerPage(
          imageBytes: _previewBytes,
          imageUrl: _previewBytes == null && _existingReceiptUrl.isNotEmpty
              ? _existingReceiptUrl
              : null,
          institutionId: widget.transaction?.institutionId,
          programId: widget.transaction?.programId,
          transactionId: widget.transaction?.id,
          title: _descriptionController.text.trim().isEmpty
              ? 'Bill / Receipt'
              : _descriptionController.text.trim(),
          subtitle: widget.programName,
        ),
      ),
    );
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
      final repo = ref.read(transactionRepositoryProvider);

      final transactionId = isEditing
          ? widget.transaction!.id
          : repo.generateTransactionId(
              institutionId: institutionId,
              programId: widget.programId,
            );

      bool hasReceipt = widget.transaction?.hasReceipt ?? false;
      String receiptUrl = _existingReceiptUrl;

      if (_selectedReceiptBytes != null) {
        await repo.saveReceipt(
          institutionId: institutionId,
          programId: widget.programId,
          transactionId: transactionId,
          bytes: _selectedReceiptBytes!,
        );
        hasReceipt = true;
        receiptUrl = '';
      } else if (_removedExistingReceipt && isEditing) {
        if (widget.transaction!.hasReceipt) {
          await repo.deleteReceipt(
            institutionId: institutionId,
            programId: widget.programId,
            transactionId: transactionId,
          );
        }
        hasReceipt = false;
        receiptUrl = '';
      }

      if (isEditing) {
        final updatedTransaction = TransactionModel(
          id: transactionId,
          amount: double.parse(_amountController.text.trim()),
          reason: _descriptionController.text.trim(),
          transactionDate: _transactionDate,
          addedByName: widget.transaction!.addedByName,
          institutionId: widget.transaction!.institutionId,
          type: _selectedType,
          programId: widget.transaction!.programId,
          programName: widget.transaction!.programName,
          receiptUrl: receiptUrl,
          hasReceipt: hasReceipt,
        );

        await repo.updateTransaction(
          institutionId: institutionId,
          programId: widget.programId,
          oldTransaction: widget.transaction!,
          newTransaction: updatedTransaction,
        );
      } else {
        final newTransaction = TransactionModel(
          id: transactionId,
          amount: double.parse(_amountController.text.trim()),
          reason: _descriptionController.text.trim(),
          transactionDate: _transactionDate,
          addedByName: addedByName,
          institutionId: institutionId,
          type: _selectedType,
          programId: widget.programId,
          programName: widget.programName,
          receiptUrl: receiptUrl,
          hasReceipt: hasReceipt,
        );

        await repo.addTransaction(
          institutionId: institutionId,
          programId: widget.programId,
          transaction: newTransaction,
        );
      }

      if (!mounted) return;

      context.pop();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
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
    final activeColor = _activeColor;
    final activeBg = _activeBgColor;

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
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: activeBg.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(
                        Icons.account_balance_wallet_outlined,
                        color: activeColor,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Program Ledger",
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          Text(
                            widget.programName,
                            style: const TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _TypeSelectorButton(
                        label: "വരവ്",
                        subtitle: "Income",
                        icon: Icons.south_west_rounded,
                        color: AppColors.success,
                        selected: _selectedType == TransactionType.income,
                        onTap: () => setState(
                          () => _selectedType = TransactionType.income,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _TypeSelectorButton(
                        label: "ചെലവ്",
                        subtitle: "Expense",
                        icon: Icons.north_east_rounded,
                        color: AppColors.danger,
                        selected: _selectedType == TransactionType.expense,
                        onTap: () => setState(
                          () => _selectedType = TransactionType.expense,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _TypeSelectorButton(
                        label: "ഓഫർ",
                        subtitle: "Offer",
                        icon: Icons.local_offer_outlined,
                        color: AppColors.warning,
                        selected: _selectedType == TransactionType.offer,
                        onTap: () => setState(
                          () => _selectedType = TransactionType.offer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: activeColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Enter an amount";
                  }
                  final parsed = double.tryParse(value.trim());
                  if (parsed == null || parsed <= 0) {
                    return "Enter a valid positive amount";
                  }
                  return null;
                },
                decoration: InputDecoration(
                  prefixText: "₹ ",
                  prefixStyle: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: activeColor,
                  ),
                  labelText: "Amount",
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: activeColor, width: 1.8),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  leading: Icon(Icons.event_outlined, color: activeColor),
                  title: const Text(
                    "Transaction Date",
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  subtitle: Text(
                    DateFormat("dd MMM yyyy").format(_transactionDate),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _pickTransactionDate,
                ),
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: "Reason / Notes",
                  hintText: "Why was this transaction made?",
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: activeColor, width: 1.6),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Bill / Receipt Attachment Section
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.receipt_long_rounded,
                          size: 19,
                          color: activeColor,
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            "Bill / Receipt (Optional)",
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        if (_hasReceipt)
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.danger,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            onPressed: _isSaving
                                ? null
                                : () {
                                    setState(() {
                                      _selectedReceiptBytes = null;
                                      _loadedExistingReceiptBytes = null;
                                      _existingReceiptUrl = '';
                                      _removedExistingReceipt = true;
                                    });
                                  },
                            icon: const Icon(Icons.delete_outline, size: 16),
                            label: const Text(
                              "Remove",
                              style: TextStyle(fontSize: 12.5),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    if (_loadingExistingReceipt)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (_hasReceipt) ...[
                      GestureDetector(
                        onTap: _openReceiptPreview,
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: SizedBox(
                                height: 170,
                                width: double.infinity,
                                child: _previewBytes != null
                                    ? Image.memory(
                                        _previewBytes!,
                                        fit: BoxFit.cover,
                                      )
                                    : _existingReceiptUrl.isNotEmpty
                                        ? Image.network(
                                            _existingReceiptUrl,
                                            fit: BoxFit.cover,
                                            loadingBuilder:
                                                (context, child, progress) {
                                              if (progress == null) {
                                                return child;
                                              }
                                              return const Center(
                                                child:
                                                    CircularProgressIndicator(),
                                              );
                                            },
                                            errorBuilder: (_, _, _) =>
                                                Container(
                                              color: AppColors.surfaceMuted,
                                              child: const Center(
                                                child: Icon(
                                                  Icons.broken_image_outlined,
                                                  color:
                                                      AppColors.textSecondary,
                                                ),
                                              ),
                                            ),
                                          )
                                        : Container(
                                            color: AppColors.surfaceMuted,
                                            child: const Center(
                                              child: Icon(
                                                Icons.receipt_long_rounded,
                                                size: 40,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                          ),
                              ),
                            ),
                            Positioned(
                              bottom: 10,
                              right: 10,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.7),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.zoom_in_rounded,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      "Tap to view",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    Row(
                      children: [
                        Expanded(
                          child: _ReceiptPickButton(
                            icon: Icons.camera_alt_outlined,
                            label: _hasReceipt ? "Retake Photo" : "Camera",
                            color: activeColor,
                            onTap: _isSaving
                                ? null
                                : () => _pickReceipt(ImageSource.camera),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ReceiptPickButton(
                            icon: Icons.photo_library_outlined,
                            label: _hasReceipt ? "Choose Another" : "Gallery",
                            color: activeColor,
                            onTap: _isSaving
                                ? null
                                : () => _pickReceipt(ImageSource.gallery),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
                height: 54,
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: activeColor,
                  ),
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
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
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

class _ReceiptPickButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const _ReceiptPickButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        side: BorderSide(color: color.withValues(alpha: 0.45)),
        backgroundColor: color.withValues(alpha: 0.05),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: onTap,
      icon: Icon(icon, size: 17),
      label: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          maxLines: 1,
          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _TypeSelectorButton extends StatelessWidget {
  final String label;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _TypeSelectorButton({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? color : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: Column(
            children: [
              Icon(
                icon,
                size: 18,
                color: selected ? Colors.white : color,
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    color: selected ? Colors.white70 : AppColors.textSecondary,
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
