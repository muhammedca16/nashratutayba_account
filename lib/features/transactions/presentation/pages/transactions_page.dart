import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:institution_account/app/app_colors.dart';
import 'package:institution_account/core/widgets/cashflow_split_bar.dart';
import 'package:institution_account/features/institution/providers/institution_provider.dart';
import 'package:institution_account/features/programs/providers/current_program_provider.dart';
import 'package:institution_account/features/programs/presentation/widgets/program_switcher_sheet.dart';
import 'package:institution_account/features/transactions/models/date_filter.dart';
import 'package:institution_account/features/transactions/models/transaction_filter.dart';
import 'package:institution_account/features/transactions/models/transaction_type.dart';
import 'package:institution_account/features/transactions/presentation/pages/widgets/transaction_list.dart';
import 'package:institution_account/features/transactions/providers/date_filter_provider.dart';
import 'package:institution_account/features/transactions/providers/transaction_filter_provider.dart';
import 'package:institution_account/features/transactions/providers/transaction_provider.dart';
import 'package:institution_account/features/transactions/providers/transaction_search_provider.dart';
import 'package:institution_account/features/transactions/services/pdf_export_service.dart';
import 'package:printing/printing.dart';

class TransactionsPage extends ConsumerStatefulWidget {
  final String programId;

  const TransactionsPage({super.key, required this.programId});

  @override
  ConsumerState<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends ConsumerState<TransactionsPage> {
  bool _isGeneratingPdf = false;
  bool _isSharingPdf = false;

  Uint8List? _cachedPdfBytes;
  String? _cachedFilterKey;

  Future<Uint8List> _getOrGeneratePdf() async {
    final search = ref.read(transactionSearchProvider);
    final filter = ref.read(transactionFilterProvider);
    final dateFilter = ref.read(dateFilterProvider);
    final currentKey = '$search-$filter-$dateFilter';

    if (_cachedPdfBytes != null && _cachedFilterKey == currentKey) {
      return _cachedPdfBytes!;
    }

    final institution = await ref.read(institutionProvider.future);
    final program = await ref.read(
      currentProgramProvider(widget.programId).future,
    );
    final allTransactions = await ref.read(
      transactionProvider((programId: widget.programId, limit: null)).future,
    );

    final filteredTransactions = allTransactions.where((transaction) {
      final matchesSearch =
          transaction.reason.toLowerCase().contains(search.toLowerCase()) ||
          transaction.amount.toString().contains(search);

      final matchesFilter =
          filter == TransactionFilter.all ||
          (filter == TransactionFilter.income &&
              transaction.type == TransactionType.income) ||
          (filter == TransactionFilter.expense &&
              transaction.type == TransactionType.expense) ||
          (filter == TransactionFilter.offer &&
              transaction.type == TransactionType.offer);

      final now = DateTime.now();
      bool matchesDate = true;

      switch (dateFilter) {
        case DateFilter.today:
          matchesDate =
              transaction.transactionDate.year == now.year &&
              transaction.transactionDate.month == now.month &&
              transaction.transactionDate.day == now.day;
          break;

        case DateFilter.week:
          matchesDate = now.difference(transaction.transactionDate).inDays <= 7;
          break;

        case DateFilter.month:
          matchesDate =
              transaction.transactionDate.year == now.year &&
              transaction.transactionDate.month == now.month;
          break;

        case DateFilter.year:
          matchesDate = transaction.transactionDate.year == now.year;
          break;

        case DateFilter.all:
          matchesDate = true;
          break;
      }

      return matchesSearch && matchesFilter && matchesDate;
    }).toList();

    final pdfBytes = await PdfExportService.generateTransactionReport(
      institution: institution,
      program: program,
      transactions: filteredTransactions,
    );

    _cachedPdfBytes = pdfBytes;
    _cachedFilterKey = currentKey;
    return pdfBytes;
  }

  Future<void> _exportPdf() async {
    if (_isGeneratingPdf || _isSharingPdf) return;

    setState(() {
      _isGeneratingPdf = true;
    });

    try {
      final program = await ref.read(
        currentProgramProvider(widget.programId).future,
      );
      final pdfBytes = await _getOrGeneratePdf();

      await Printing.layoutPdf(
        onLayout: (format) => pdfBytes,
        name: '${program.name}_Report.pdf',
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to generate PDF: ${e.toString()}')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isGeneratingPdf = false;
        });
      }
    }
  }

  Future<void> _sharePdf() async {
    if (_isSharingPdf || _isGeneratingPdf) return;

    setState(() {
      _isSharingPdf = true;
    });

    try {
      final program = await ref.read(
        currentProgramProvider(widget.programId).future,
      );
      final pdfBytes = await _getOrGeneratePdf();

      await Printing.sharePdf(
        bytes: pdfBytes,
        filename: '${program.name}_Report.pdf',
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to share PDF: ${e.toString()}')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSharingPdf = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final programAsync = ref.watch(currentProgramProvider(widget.programId));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          programAsync.maybeWhen(
            data: (p) => p.name,
            orElse: () => "Transactions",
          ),
        ),
        actions: [
          IconButton(
            tooltip: "Switch Program",
            icon: const Icon(Icons.swap_horiz_rounded),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (_) => ProgramSwitcherSheet(
                  currentProgramId: widget.programId,
                  openTransactions: true,
                ),
              );
            },
          ),
          IconButton(
            icon: _isSharingPdf
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  )
                : const Icon(Icons.share_outlined),
            tooltip: "Share PDF",
            onPressed: (_isSharingPdf || _isGeneratingPdf) ? null : _sharePdf,
          ),
          IconButton(
            icon: _isGeneratingPdf
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  )
                : const Icon(Icons.picture_as_pdf_outlined),
            tooltip: "Export PDF",
            onPressed: (_isGeneratingPdf || _isSharingPdf) ? null : _exportPdf,
          ),
        ],
      ),
      floatingActionButton: programAsync.hasValue
          ? FloatingActionButton.extended(
              onPressed: () {
                final program = programAsync.value!;
                context.push(
                  '/add-transaction',
                  extra: {
                    'programId': program.id,
                    'programName': program.name,
                    'type': TransactionType.income,
                  },
                );
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                "Add Entry",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 92),
        children: [
          programAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => Text(e.toString()),
            data: (program) {
              final isPositive = program.balance >= 0;
              final balanceColor = isPositive
                  ? AppColors.success
                  : AppColors.danger;

              return Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "ബാലൻസ്",
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Text(
                          "₹ ${program.balance.toStringAsFixed(2)}",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: balanceColor,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    CashflowSplitBar(
                      income: program.income,
                      expense: program.expense,
                      height: 6,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryPill(
                            label: "വരവ്",
                            amount: program.income,
                            color: AppColors.success,
                            background: AppColors.successLight,
                            icon: Icons.south_west_rounded,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _SummaryPill(
                            label: "ചെലവ്",
                            amount: program.expense,
                            color: AppColors.danger,
                            background: AppColors.dangerLight,
                            icon: Icons.north_east_rounded,
                          ),
                        ),
                      ],
                    ),
                    if (program.offer > 0) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.warningLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "ഓഫർ",
                              style: TextStyle(
                                color: AppColors.warning,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              "₹ ${program.offer.toStringAsFixed(2)}",
                              style: const TextStyle(
                                color: AppColors.warning,
                                fontWeight: FontWeight.w700,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 14),

          Consumer(
            builder: (context, ref, _) {
              final filter = ref.watch(transactionFilterProvider);

              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterChip(
                      label: "All",
                      selected: filter == TransactionFilter.all,
                      selectedColor: AppColors.primary,
                      onTap: () =>
                          ref.read(transactionFilterProvider.notifier).state =
                              TransactionFilter.all,
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: "വരവ്",
                      selected: filter == TransactionFilter.income,
                      selectedColor: AppColors.success,
                      onTap: () =>
                          ref.read(transactionFilterProvider.notifier).state =
                              TransactionFilter.income,
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: "ചെലവ്",
                      selected: filter == TransactionFilter.expense,
                      selectedColor: AppColors.danger,
                      onTap: () =>
                          ref.read(transactionFilterProvider.notifier).state =
                              TransactionFilter.expense,
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: "ഓഫർ",
                      selected: filter == TransactionFilter.offer,
                      selectedColor: AppColors.warning,
                      onTap: () =>
                          ref.read(transactionFilterProvider.notifier).state =
                              TransactionFilter.offer,
                    ),
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 10),

          Consumer(
            builder: (context, ref, _) {
              final dateFilter = ref.watch(dateFilterProvider);

              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterChip(
                      label: "All Dates",
                      selected: dateFilter == DateFilter.all,
                      selectedColor: AppColors.ledgerSlate,
                      onTap: () => ref.read(dateFilterProvider.notifier).state =
                          DateFilter.all,
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: "Today",
                      selected: dateFilter == DateFilter.today,
                      selectedColor: AppColors.ledgerSlate,
                      onTap: () => ref.read(dateFilterProvider.notifier).state =
                          DateFilter.today,
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: "Week",
                      selected: dateFilter == DateFilter.week,
                      selectedColor: AppColors.ledgerSlate,
                      onTap: () => ref.read(dateFilterProvider.notifier).state =
                          DateFilter.week,
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: "Month",
                      selected: dateFilter == DateFilter.month,
                      selectedColor: AppColors.ledgerSlate,
                      onTap: () => ref.read(dateFilterProvider.notifier).state =
                          DateFilter.month,
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: "Year",
                      selected: dateFilter == DateFilter.year,
                      selectedColor: AppColors.ledgerSlate,
                      onTap: () => ref.read(dateFilterProvider.notifier).state =
                          DateFilter.year,
                    ),
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 14),

          TextField(
            decoration: const InputDecoration(
              hintText: "Search by reason or amount...",
              prefixIcon: Icon(
                Icons.search_rounded,
                color: AppColors.textSecondary,
              ),
            ),
            onChanged: (value) {
              ref.read(transactionSearchProvider.notifier).state = value
                  .toLowerCase();
            },
          ),

          const SizedBox(height: 16),

          TransactionList(programId: widget.programId),
        ],
      ),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;
  final Color background;
  final IconData icon;

  const _SummaryPill({
    required this.label,
    required this.amount,
    required this.color,
    required this.background,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: background.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, size: 17, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "₹ ${amount.toStringAsFixed(2)}",
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: color,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color selectedColor;
  final VoidCallback onTap;

  const _FilterChip({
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
