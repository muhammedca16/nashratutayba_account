import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_quill/flutter_quill.dart' as quill;
import 'package:institution_account/app/app_colors.dart';
import 'package:institution_account/features/report/providers/report_repository_provider.dart';
import 'package:institution_account/models/report_model.dart';

class UpsertReportScreen extends ConsumerStatefulWidget {
  final String programId;
  final String programName;
  final ReportModel? report;

  const UpsertReportScreen({
    super.key,
    required this.programId,
    required this.programName,
    this.report,
  });

  @override
  ConsumerState<UpsertReportScreen> createState() => _UpsertReportScreenState();
}

class _UpsertReportScreenState extends ConsumerState<UpsertReportScreen> {
  late quill.QuillController _controller;
  bool _isLoading = false;

  bool get isEditing => widget.report != null;

  @override
  void initState() {
    super.initState();
    _initQuillController();
  }

  void _initQuillController() {
    if (widget.report != null && widget.report!.description.isNotEmpty) {
      try {
        // Try parsing existing data as Quill JSON
        final myJSON = jsonDecode(widget.report!.description);
        _controller = quill.QuillController(
          document: quill.Document.fromJson(myJSON),
          selection: const TextSelection.collapsed(offset: 0),
        );
      } catch (e) {
        // Fallback for older reports saved as plain text
        _controller = quill.QuillController(
          document: quill.Document()..insert(0, widget.report!.description),
          selection: const TextSelection.collapsed(offset: 0),
        );
      }
    } else {
      // Start fresh
      _controller = quill.QuillController.basic();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _saveReport() async {
    // Check if the editor is empty
    if (_controller.document.isEmpty()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Report description cannot be empty')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('User not authenticated.');

      final repo = ref.read(reportRepositoryProvider);

      // Convert the rich text document into a JSON string to save in DB
      final jsonContent = jsonEncode(_controller.document.toDelta().toJson());

      if (isEditing) {
        await repo.updateReport(
          institutionId: user.uid,
          programId: widget.programId,
          reportId: widget.report!.id,
          description: jsonContent,
        );
      } else {
        await repo.addReport(
          institutionId: user.uid,
          programId: widget.programId,
          description: jsonContent,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isEditing ? 'Report updated!' : 'Report added!'),
            backgroundColor: Colors.green,
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Report' : 'Add Report')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.folder_outlined,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.programName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Ready-made Rich Text Toolbar!
            // The New Toolbar (v10+)
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: quill.QuillSimpleToolbar(
                controller: _controller,
                config: const quill.QuillSimpleToolbarConfig(
                  showFontFamily: false,
                  showSearchButton: false,
                  showInlineCode: false,
                  showCodeBlock: false,
                  showStrikeThrough: false,
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Rich Text Editor Canvas
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: quill.QuillEditor.basic(
                  controller: _controller,
                  config: const quill.QuillEditorConfig(
                    placeholder: 'Type your report here...',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: _isLoading ? null : _saveReport,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(isEditing ? 'Update Report' : 'Save Report'),
            ),
          ],
        ),
      ),
    );
  }
}
