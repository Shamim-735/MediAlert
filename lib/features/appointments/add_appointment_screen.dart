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
import '../../data/models/appointment_model.dart';
import '../../state/app_controller.dart';

class AddAppointmentScreen extends StatefulWidget {
  final AppointmentModel? existing;

  const AddAppointmentScreen({super.key, this.existing});

  @override
  State<AddAppointmentScreen> createState() => _AddAppointmentScreenState();
}

class _AddAppointmentScreenState extends State<AddAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _doctorCtrl;
  late final TextEditingController _specCtrl;
  late final TextEditingController _clinicCtrl;
  late final TextEditingController _notesCtrl;

  DateTime _dateTime = DateTime.now().add(const Duration(days: 1));
  bool _reminderEnabled = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final a = widget.existing;
    _doctorCtrl = TextEditingController(text: a?.doctorName ?? '');
    _specCtrl = TextEditingController(text: a?.specialization ?? 'General Medicine');
    _clinicCtrl = TextEditingController(text: a?.clinic ?? '');
    _notesCtrl = TextEditingController(text: a?.notes ?? '');
    if (a != null) {
      _dateTime = a.dateTime;
      _reminderEnabled = a.reminderEnabled;
    }
  }

  @override
  void dispose() {
    _doctorCtrl.dispose();
    _specCtrl.dispose();
    _clinicCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dateTime,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dateTime),
    );
    if (time == null || !mounted) return;
    setState(() {
      _dateTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final controller = AppScope.of(context);
      final model = AppointmentModel(
        id: widget.existing?.id ?? const Uuid().v4(),
        userId: controller.currentUser!.id,
        doctorName: _doctorCtrl.text.trim(),
        specialization: _specCtrl.text.trim(),
        clinic: _clinicCtrl.text.trim(),
        dateTime: _dateTime,
        notes: _notesCtrl.text.trim(),
        reminderEnabled: _reminderEnabled,
        notificationId: widget.existing?.notificationId,
        isCompleted: widget.existing?.isCompleted ?? false,
      );
      await controller.saveAppointment(model);
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MintGradientScaffold(
      appBar: AppBar(title: Text(l10n.t('add_appointment'))),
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
                  controller: _doctorCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.t('doctor_name'),
                    prefixIcon: const Icon(
                      Icons.person_outline_rounded,
                      color: AppColors.primaryGreenDark,
                      size: 20,
                    ),
                  ),
                  validator: (v) =>
                      Validators.requiredField(v, l10n.t('doctor_name')),
                ),
                const SizedBox(height: AppSpacing.md),
                SearchableSelectorField(
                  controller: _specCtrl,
                  labelText: l10n.t('specialization'),
                  hintText: 'Select or type specialization',
                  prefixIcon: Icons.medical_information_outlined,
                  pickerTitle: l10n.t('select_specialization'),
                  suggestions: BangladeshMedicalData.specializations,
                  validator: (v) =>
                      Validators.requiredField(v, l10n.t('specialization')),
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
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.event_rounded,
                      color: AppColors.primaryGreen),
                  title: Text(l10n.t('date')),
                  subtitle: Text(DateFormatters.dateTimeShort(_dateTime)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _pickDateTime,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeColor: AppColors.primaryGreen,
                  title: Text(l10n.t('enable_reminder')),
                  value: _reminderEnabled,
                  onChanged: (v) => setState(() => _reminderEnabled = v),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _notesCtrl,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: l10n.t('appointment_notes'),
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
                      : Text(l10n.t('add_appointment')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
