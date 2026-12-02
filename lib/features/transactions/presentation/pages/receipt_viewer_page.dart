import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/transaction_repository_provider.dart';

class ReceiptViewerPage extends ConsumerStatefulWidget {
  final String? imageUrl;
  final Uint8List? imageBytes;
  final String? institutionId;
  final String? programId;
  final String? transactionId;
  final String title;
  final String? subtitle;

  const ReceiptViewerPage({
    super.key,
    this.imageUrl,
    this.imageBytes,
    this.institutionId,
    this.programId,
    this.transactionId,
    this.title = 'Bill / Receipt',
    this.subtitle,
  }) : assert(
          imageUrl != null ||
              imageBytes != null ||
              (institutionId != null &&
                  programId != null &&
                  transactionId != null),
        );

  @override
  ConsumerState<ReceiptViewerPage> createState() => _ReceiptViewerPageState();
}

class _ReceiptViewerPageState extends ConsumerState<ReceiptViewerPage> {
  Uint8List? _loadedBytes;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadedBytes = widget.imageBytes;
    if (_loadedBytes == null &&
        (widget.imageUrl == null || widget.imageUrl!.isEmpty) &&
        widget.institutionId != null &&
        widget.programId != null &&
        widget.transactionId != null) {
      _fetchReceipt();
    }
  }

  Future<void> _fetchReceipt() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final bytes = await ref.read(transactionRepositoryProvider).getReceiptBytes(
            institutionId: widget.institutionId!,
            programId: widget.programId!,
            transactionId: widget.transactionId!,
          );

      if (!mounted) return;
      if (bytes == null) {
        setState(() {
          _error = 'Receipt image not found.';
          _loading = false;
        });
        return;
      }

      setState(() {
        _loadedBytes = bytes;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load receipt image.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F12),
      appBar: AppBar(
        backgroundColor: Colors.black.withValues(alpha: 0.75),
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (widget.subtitle != null && widget.subtitle!.isNotEmpty)
              Text(
                widget.subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
      ),
      body: Center(
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const CircularProgressIndicator(color: Colors.white);
    }

    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.broken_image_outlined,
              size: 56,
              color: Colors.white54,
            ),
            const SizedBox(height: 12),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            if (widget.institutionId != null) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white38),
                ),
                onPressed: _fetchReceipt,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Retry'),
              ),
            ],
          ],
        ),
      );
    }

    if (_loadedBytes != null) {
      return InteractiveViewer(
        minScale: 0.8,
        maxScale: 5.0,
        child: Image.memory(
          _loadedBytes!,
          fit: BoxFit.contain,
        ),
      );
    }

    if (widget.imageUrl != null && widget.imageUrl!.isNotEmpty) {
      return InteractiveViewer(
        minScale: 0.8,
        maxScale: 5.0,
        child: Image.network(
          widget.imageUrl!,
          fit: BoxFit.contain,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            final expected = loadingProgress.expectedTotalBytes;
            final loaded = loadingProgress.cumulativeBytesLoaded;
            return Center(
              child: CircularProgressIndicator(
                color: Colors.white,
                value: expected != null ? loaded / expected : null,
              ),
            );
          },
          errorBuilder: (_, _, _) => const Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.broken_image_outlined,
                  size: 56,
                  color: Colors.white54,
                ),
                SizedBox(height: 12),
                Text(
                  'Unable to load receipt image.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
