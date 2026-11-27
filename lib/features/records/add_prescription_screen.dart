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
import '../../data/models/prescription_model.dart';
import '../../data/services/document_storage_service.dart';
import '../../state/app_controller.dart';

class AddPrescriptionScreen extends StatefulWidget {
  final PrescriptionModel? existing;

  const AddPrescriptionScreen({super.key, this.existing});

  @override
  State<AddPrescriptionScreen> createState() => _AddPrescriptionScreenState();
}

class _AddPrescriptionScreenState extends State<AddPrescriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _doctorCtrl;
  late final TextEditingController _clinicCtrl;
  late final TextEditingController _diagnosisCtrl;
  late final TextEditingController _notesCtrl;

  String _category = 'General';
  DateTime _date = DateTime.now();
  StoredDocumentResult? _attached;
  bool _saving = false;

  static const _categories = [
    'General',
    'Cardiology',
    'Antihistamine',
    'Antibiotic',
    'Gastric',
    'Diabetes',
    'Dermatology',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    _titleCtrl = TextEditingController(text: p?.title ?? '');
    _doctorCtrl = TextEditingController(text: p?.doctorName ?? '');
    _clinicCtrl = TextEditingController(text: p?.hospitalClinic ?? '');
    _diagnosisCtrl = TextEditingController(text: p?.diagnosis ?? '');
    _notesCtrl = TextEditingController(text: p?.notes ?? '');
    if (p != null) {
      _category = _categories.contains(p.category) ? p.category : 'General';
      _date = p.date;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _doctorCtrl.dispose();
    _clinicCtrl.dispose();
    _diagnosisCtrl.dispose();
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
      final model = PrescriptionModel(
        id: widget.existing?.id ?? const Uuid().v4(),
        userId: controller.currentUser!.id,
        title: _titleCtrl.text.trim(),
        doctorName: _doctorCtrl.text.trim(),
        hospitalClinic: _clinicCtrl.text.trim(),
        diagnosis: _diagnosisCtrl.text.trim(),
        category: _category,
        date: _date,
        encryptedFilePath:
            _attached?.encryptedPath ?? widget.existing?.encryptedFilePath,
        fileType: _attached?.fileType ?? widget.existing?.fileType,
        notes: _notesCtrl.text.trim(),
      );
      await controller.savePrescription(model);
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MintGradientScaffold(
      appBar: AppBar(title: Text(l10n.t('add_prescription'))),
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
                    labelText: 'Title',
                    hintText: 'e.g., Dermatology Follow-up Rx',
                  ),
                  validator: (v) => Validators.requiredField(v, 'Title'),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _doctorCtrl,
                  decoration: InputDecoration(labelText: l10n.t('doctor_name')),
                  validator: (v) =>
                      Validators.requiredField(v, l10n.t('doctor_name')),
                ),
                const SizedBox(height: AppSpacing.md),
                SearchableSelectorField(
                  controller: _clinicCtrl,
                  labelText: l10n.t('hospital_clinic'),
                  hintText: 'Select (Square, Evercare...) or type name',
                  prefixIcon: Icons.local_hospital_outlined,
                  pickerTitle: l10n.t('select_hospital'),
                  suggestions: BangladeshMedicalData.hospitalsAndClinics,
                  validator: (v) =>
                      Validators.requiredField(v, l10n.t('hospital_clinic')),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _diagnosisCtrl,
                  decoration: InputDecoration(labelText: l10n.t('diagnosis')),
                  validator: (v) =>
                      Validators.requiredField(v, l10n.t('diagnosis')),
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<String>(
                  value: _categories.contains(_category) ? _category : 'General',
                  decoration: InputDecoration(labelText: l10n.t('category')),
                  items: _categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _category = v);
                  },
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
                      : Text(l10n.t('add_prescription')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
