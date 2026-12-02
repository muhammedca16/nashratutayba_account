import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_quill/flutter_quill.dart' as quill;

import 'package:institution_account/app/app_colors.dart';
import 'package:institution_account/features/report/providers/report_provider.dart';
import 'package:institution_account/features/report/providers/report_repository_provider.dart';
import 'package:institution_account/models/report_model.dart';

class ReportScreen extends ConsumerWidget {
  final String programId;
  final String programName;

  const ReportScreen({
    super.key,
    required this.programId,
    required this.programName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (programId.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(
          child: Text(
            'Invalid Program ID passed to this screen.',
            style: TextStyle(color: Colors.red, fontSize: 16),
          ),
        ),
      );
    }

    final reportsAsync = ref.watch(reportProvider((programId: programId, limit: null)));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "$programName റിപ്പോർട്ട്",
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: reportsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Error loading reports: $err',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ),
        data: (reports) {
          if (reports.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.assignment_outlined, size: 64, color: Colors.grey),
                  const SizedBox(height: 12),
                  Text(
                    'No reports found for $programName',
                    style: const TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: reports.length,
            padding: const EdgeInsets.all(16),
            itemBuilder: (context, index) {
              final ReportModel report = reports[index];

              return ReportCardViewer(
                key: ValueKey(report.id.isNotEmpty ? report.id : index.toString()),
                report: report,
                programId: programId,
                programName: programName,
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.push(
            '/upsert-report',
            extra: {
              'programId': programId,
              'programName': programName,
              'report': null,
            },
          );
        },
        label: const Text('Add Report'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}

/// Extracted into a ConsumerStatefulWidget to manage the QuillController
/// lifecycle efficiently without recreating it while scrolling the ListView.
class ReportCardViewer extends ConsumerStatefulWidget {
  final ReportModel report;
  final String programId;
  final String programName;

  const ReportCardViewer({
    super.key,
    required this.report,
    required this.programId,
    required this.programName,
  });

  @override
  ConsumerState<ReportCardViewer> createState() => _ReportCardViewerState();
}

class _ReportCardViewerState extends ConsumerState<ReportCardViewer> {
  late quill.QuillController _viewerController;

  @override
  void initState() {
    super.initState();
    _initController();
  }

  void _initController() {
    if (widget.report.description.isEmpty) {
      _viewerController = quill.QuillController.basic();
      return;
    }

    try {
      // Decode the saved JSON from Flutter Quill
      final myJSON = jsonDecode(widget.report.description);
      _viewerController = quill.QuillController(
        document: quill.Document.fromJson(myJSON),
        selection: const TextSelection.collapsed(offset: 0),
      );
    } catch (e) {
      // Fallback for older reports saved as plain text or Markdown
      _viewerController = quill.QuillController(
        document: quill.Document()..insert(0, widget.report.description),
        selection: const TextSelection.collapsed(offset: 0),
      );
    }
  }

  @override
  void didUpdateWidget(covariant ReportCardViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Refresh the controller if the report data updates from Riverpod
    if (oldWidget.report.description != widget.report.description) {
      _initController();
    }
  }

  @override
  void dispose() {
    _viewerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // The Rich Text Viewer
            quill.QuillEditor.basic(
              controller: _viewerController,
              config: const quill.QuillEditorConfig(),
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                  ),
                  onPressed: () {
                    context.push(
                      '/upsert-report',
                      extra: {
                        'programId': widget.programId,
                        'programName': widget.programName,
                        'report': widget.report,
                      },
                    );
                  },
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit'),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.danger,
                  ),
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Delete Report'),
                        content: const Text('Are you sure you want to delete?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Cancel'),
                          ),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.danger,
                              minimumSize: const Size(84, 40),
                            ),
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    );

                    if (confirm == true) {
                      final user = FirebaseAuth.instance.currentUser;
                      if (user != null) {
                        await ref.read(reportRepositoryProvider).deleteReport(
                              institutionId: user.uid,
                              programId: widget.programId,
                              reportId: widget.report.id,
                            );
                      }
                    }
                  },
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}