import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../core/data/bangladesh_medical_data.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/date_formatters.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/mint_gradient_scaffold.dart';
import '../../core/widgets/searchable_selector_field.dart';
import '../../data/models/lab_report_model.dart';
import '../../data/services/document_storage_service.dart';
import '../../state/app_controller.dart';

class AddLabReportScreen extends StatefulWidget {
  final LabReportModel? existing;

  const AddLabReportScreen({super.key, this.existing});

  @override
  State<AddLabReportScreen> createState() => _AddLabReportScreenState();
}

class _AddLabReportScreenState extends State<AddLabReportScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _labNameCtrl;
  late final TextEditingController _summaryCtrl;
  late final TextEditingController _notesCtrl;

  String _category = 'Blood Test';
  DateTime _date = DateTime.now();
  StoredDocumentResult? _attached;
  bool _saving = false;

  static const _categories = [
    'Blood Test',
    'Biochemistry',
    'Imaging',
    'Hematology',
    'Radiology',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    final r = widget.existing;
    _titleCtrl = TextEditingController(text: r?.title ?? '');
    _labNameCtrl = TextEditingController(text: r?.labName ?? '');
    _summaryCtrl = TextEditingController(text: r?.summaryResult ?? '');
    _notesCtrl = TextEditingController(text: r?.notes ?? '');
    if (r != null) {
      _category = _categories.contains(r.testCategory) ? r.testCategory : 'Blood Test';
      _date = r.testDate;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _labNameCtrl.dispose();
    _summaryCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _captureCamera() async {
    try {
      final res =
          await AppScope.of(context).documentStorageService.captureWithCamera();
      if (res != null && mounted) setState(() => _attached = res);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _pickFile() async {
    try {
      final res = await AppScope.of(context)
          .documentStorageService
          .pickMedicalDocument();
      if (res != null && mounted) setState(() => _attached = res);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final controller = AppScope.of(context);
      final model = LabReportModel(
        id: widget.existing?.id ?? const Uuid().v4(),
        userId: controller.currentUser!.id,
        title: _titleCtrl.text.trim(),
        testCategory: _category,
        labName: _labNameCtrl.text.trim(),
        testDate: _date,
        summaryResult: _summaryCtrl.text.trim(),
        notes: _notesCtrl.text.trim(),
        encryptedFilePath:
            _attached?.encryptedPath ?? widget.existing?.encryptedFilePath,
        fileType: _attached?.fileType ?? widget.existing?.fileType,
      );
      await controller.saveLabReport(model);
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MintGradientScaffold(
      appBar: AppBar(title: Text(l10n.t('add_lab_report'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: GlassCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Test Name',
                    hintText: 'e.g., Complete Blood Count (CBC)',
                  ),
                  validator: (v) => Validators.requiredField(v, 'Test name'),
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<String>(
                  value:
                      _categories.contains(_category) ? _category : 'Blood Test',
                  decoration:
                      InputDecoration(labelText: l10n.t('test_category')),
                  items: _categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _category = v);
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                SearchableSelectorField(
                  controller: _labNameCtrl,
                  labelText: l10n.t('lab_name'),
                  hintText: 'Select (Popular, Chevron, Ibn Sina...) or type name',
                  prefixIcon: Icons.biotech_outlined,
                  pickerTitle: l10n.t('select_lab'),
                  suggestions: BangladeshMedicalData.diagnosticLabs,
                  validator: (v) =>
                      Validators.requiredField(v, l10n.t('lab_name')),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _summaryCtrl,
                  decoration:
                      InputDecoration(labelText: l10n.t('summary_result')),
                ),
                const SizedBox(height: AppSpacing.md),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_today_rounded,
                      color: AppColors.primaryGreen),
                  title: Text(l10n.t('date')),
                  subtitle: Text(DateFormatters.fullDate(_date)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _date,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2035),
                    );
                    if (picked != null) setState(() => _date = picked);
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _captureCamera,
                        icon: const Icon(Icons.camera_alt_outlined, size: 18),
                        label: Text(l10n.t('scan_camera')),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickFile,
                        icon: const Icon(Icons.upload_file_rounded, size: 18),
                        label: Text(l10n.t('choose_file')),
                      ),
                    ),
                  ],
                ),
                if (_attached != null ||
                    widget.existing?.encryptedFilePath != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.pillMintBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.lock_rounded,
                            size: 16, color: AppColors.primaryGreenDark),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _attached?.displayName ??
                                l10n.t('document_attached'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryGreenDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _notesCtrl,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: l10n.t('notes_description'),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(l10n.t('add_lab_report')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
