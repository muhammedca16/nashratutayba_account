import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:institution_account/features/institution/providers/institution_provider.dart';
import 'package:institution_account/features/programs/providers/current_program_provider.dart';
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
        title: const Text("Transactions"),
        actions: [
          IconButton(
            icon: _isSharingPdf
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.share),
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
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.picture_as_pdf),
            tooltip: "Export PDF",
            onPressed: (_isGeneratingPdf || _isSharingPdf) ? null : _exportPdf,
          ),
        ],
      ),
      body:  ListView(
          padding: const EdgeInsets.all(16),
          children: [
            programAsync.when(
              loading: () => const CircularProgressIndicator(),
              error: (e, _) => Text(e.toString()),
              data: (program) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "വരവ്",
                              style: TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text("₹ ${program.income.toStringAsFixed(2)}"),
                          ],
                        ),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "ചെലവ്",
                              style: TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text("₹ ${program.expense.toStringAsFixed(2)}"),
                          ],
                        ),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "ബാലൻസ്",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              "₹ ${program.balance.toStringAsFixed(2)}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                        const Divider(),
                        if (program.offer > 0) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "ഓഫർ",
                              style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              "₹ ${program.offer.toStringAsFixed(2)}",
                            ),
                          ],
                        ),
                        ]
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            Consumer(
              builder: (context, ref, _) {
                final filter = ref.watch(transactionFilterProvider);

                return Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text("All"),
                      selected: filter == TransactionFilter.all,
                      onSelected: (_) {
                        ref.read(transactionFilterProvider.notifier).state =
                            TransactionFilter.all;
                      },
                    ),
                    ChoiceChip(
                      label: const Text("വരവ്"),
                      selected: filter == TransactionFilter.income,
                      onSelected: (_) {
                        ref.read(transactionFilterProvider.notifier).state =
                            TransactionFilter.income;
                      },
                    ),
                    ChoiceChip(
                      label: const Text("ചെലവ്"),
                      selected: filter == TransactionFilter.expense,
                      onSelected: (_) {
                        ref.read(transactionFilterProvider.notifier).state =
                            TransactionFilter.expense;
                      },
                    ),
                    ChoiceChip(
                      label: const Text("ഓഫർ"),
                      selected: filter == TransactionFilter.offer,
                      onSelected: (_) {
                        ref.read(transactionFilterProvider.notifier).state =
                            TransactionFilter.offer;
                      },
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            Consumer(
              builder: (context, ref, _) {
                final dateFilter = ref.watch(dateFilterProvider);

                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: const Text("All"),
                        selected: dateFilter == DateFilter.all,
                        onSelected: (_) {
                          ref.read(dateFilterProvider.notifier).state =
                              DateFilter.all;
                        },
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text("Today"),
                        selected: dateFilter == DateFilter.today,
                        onSelected: (_) {
                          ref.read(dateFilterProvider.notifier).state =
                              DateFilter.today;
                        },
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text("Week"),
                        selected: dateFilter == DateFilter.week,
                        onSelected: (_) {
                          ref.read(dateFilterProvider.notifier).state =
                              DateFilter.week;
                        },
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text("Month"),
                        selected: dateFilter == DateFilter.month,
                        onSelected: (_) {
                          ref.read(dateFilterProvider.notifier).state =
                              DateFilter.month;
                        },
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text("Year"),
                        selected: dateFilter == DateFilter.year,
                        onSelected: (_) {
                          ref.read(dateFilterProvider.notifier).state =
                              DateFilter.year;
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: InputDecoration(
                hintText: "Search...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                ref.read(transactionSearchProvider.notifier).state = value
                    .toLowerCase();
              },
            ),
            
            const SizedBox(height: 16),
            TransactionList(programId: widget.programId,),

          ],
        ),
      );
  }
}
