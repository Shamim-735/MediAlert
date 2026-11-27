import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/mint_gradient_scaffold.dart';
import '../../state/app_controller.dart';

/// Decrypts an AES-256 stored image or PDF on-the-fly for private in-app preview or export.
class DocumentPreviewScreen extends StatefulWidget {
  final String title;
  final String encryptedPath;
  final String fileType;

  const DocumentPreviewScreen({
    super.key,
    required this.title,
    required this.encryptedPath,
    required this.fileType,
  });

  @override
  State<DocumentPreviewScreen> createState() => _DocumentPreviewScreenState();
}

class _DocumentPreviewScreenState extends State<DocumentPreviewScreen> {
  Uint8List? _bytes;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_bytes == null && _error == null) {
      _decrypt();
    }
  }

  Future<void> _decrypt() async {
    try {
      final bytes = await AppScope.of(context)
          .documentStorageService
          .readDecryptedBytes(widget.encryptedPath);
      if (mounted) setState(() => _bytes = bytes);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isImage = ['jpg', 'jpeg', 'png'].contains(widget.fileType.toLowerCase());

    return MintGradientScaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            tooltip: l10n.t('export_document'),
            onPressed: () => AppScope.of(context)
                .documentStorageService
                .openDecryptedExternally(
                  widget.encryptedPath,
                  widget.fileType,
                  widget.title,
                ),
            icon: const Icon(Icons.open_in_new_rounded),
          ),
        ],
      ),
      body: Center(
        child: _error != null
            ? Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Text(_error!, textAlign: TextAlign.center),
              )
            : _bytes == null
                ? const CircularProgressIndicator(color: AppColors.primaryGreen)
                : isImage
                    ? InteractiveViewer(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Image.memory(_bytes!),
                          ),
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: GlassCard(
                          padding: const EdgeInsets.all(AppSpacing.xl),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.picture_as_pdf_rounded,
                                size: 64,
                                color: AppColors.statusMissed,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                widget.title,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'AES-256 Decrypted PDF (${(_bytes!.length / 1024).toStringAsFixed(1)} KB)',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              ElevatedButton.icon(
                                onPressed: () => AppScope.of(context)
                                    .documentStorageService
                                    .openDecryptedExternally(
                                      widget.encryptedPath,
                                      widget.fileType,
                                      widget.title,
                                    ),
                                icon: const Icon(Icons.open_in_new_rounded),
                                label: Text(l10n.t('export_document')),
                              ),
                            ],
                          ),
                        ),
                      ),
      ),
    );
  }
}
