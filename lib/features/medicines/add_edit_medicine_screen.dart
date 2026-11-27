import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../core/data/bangladesh_medical_data.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/date_formatters.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/medicine_icon_art.dart';
import '../../core/widgets/mint_gradient_scaffold.dart';
import '../../core/widgets/searchable_selector_field.dart';
import '../../data/models/medicine_model.dart';
import '../../state/app_controller.dart';

class AddEditMedicineScreen extends StatefulWidget {
  final MedicineModel? existingMedicine;
  final List<MedicationScheduleModel>? existingSchedules;

  const AddEditMedicineScreen({
    super.key,
    this.existingMedicine,
    this.existingSchedules,
  });

  @override
  State<AddEditMedicineScreen> createState() => _AddEditMedicineScreenState();
}

class _AddEditMedicineScreenState extends State<AddEditMedicineScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _dosageCtrl;
  late final TextEditingController _frequencyCtrl;
  late final TextEditingController _durationCtrl;
  late final TextEditingController _descCtrl;

  String _category = 'Antibiotic';
  String _foodInstruction = 'Before eating';
  String _iconType = 'tablet';
  List<TimeOfDay> _times = [const TimeOfDay(hour: 8, minute: 0)];
  bool _saving = false;

  static const _categories = [
    'Antibiotic',
    'NSAID',
    'Antihistamine',
    'Gastric',
    'ACE',
    'Diabetes',
    'Vitamin',
    'Other',
  ];
  static const _foodOptions = ['Before eating', 'After eating', 'With food'];
  static const _iconOptions = ['tablet', 'capsule', 'bottle', 'blister'];

  @override
  void initState() {
    super.initState();
    final m = widget.existingMedicine;
    _nameCtrl = TextEditingController(text: m?.name ?? '');
    _dosageCtrl = TextEditingController(text: m?.dosage ?? '1 pill');
    _frequencyCtrl = TextEditingController(text: m?.frequency ?? 'Daily');
    _durationCtrl =
        TextEditingController(text: (m?.durationDays ?? 14).toString());
    _descCtrl = TextEditingController(text: m?.description ?? '');
    if (m != null) {
      _category = _categories.contains(m.category) ? m.category : 'Other';
      _foodInstruction = _foodOptions.contains(m.foodInstruction)
          ? m.foodInstruction
          : 'After eating';
      _iconType = _iconOptions.contains(m.iconType) ? m.iconType : 'tablet';
    }
    if (widget.existingSchedules != null &&
        widget.existingSchedules!.isNotEmpty) {
      _times = widget.existingSchedules!
          .map((s) => TimeOfDay(hour: s.hour, minute: s.minute))
          .toList();
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _dosageCtrl.dispose();
    _frequencyCtrl.dispose();
    _durationCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _applyPredefinedMedicine(String selectedName) {
    final matches = BangladeshMedicalData.medicines.where(
      (m) => m.name.toLowerCase() == selectedName.toLowerCase(),
    );
    if (matches.isEmpty) return;
    final preset = matches.first;
    setState(() {
      _category =
          _categories.contains(preset.category) ? preset.category : 'Other';
      _dosageCtrl.text = preset.defaultDosage;
      _foodInstruction = preset.foodInstruction;
      _iconType = preset.iconType;
      _descCtrl.text = preset.description;
    });
  }

  Future<void> _addTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked != null) {
      setState(() => _times.add(picked));
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final controller = AppScope.of(context);
      final userId = controller.currentUser!.id;
      final med = MedicineModel(
        id: widget.existingMedicine?.id ?? const Uuid().v4(),
        userId: userId,
        name: _nameCtrl.text.trim(),
        category: _category,
        dosage: _dosageCtrl.text.trim(),
        frequency: _frequencyCtrl.text.trim(),
        durationDays: int.parse(_durationCtrl.text.trim()),
        foodInstruction: _foodInstruction,
        description: _descCtrl.text.trim(),
        iconType: _iconType,
        startDate: widget.existingMedicine?.startDate ?? DateTime.now(),
      );
      await controller.saveMedicine(med, _times);
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isEdit = widget.existingMedicine != null;

    final medNames =
        BangladeshMedicalData.medicines.map((m) => m.name).toList();
    final medSubtitles = {
      for (final m in BangladeshMedicalData.medicines)
        m.name: '${m.genericName} • ${m.category}',
    };

    return MintGradientScaffold(
      appBar: AppBar(
        title: Text(
          isEdit ? l10n.t('edit_medicine') : l10n.t('add_medicine'),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: GlassCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SearchableSelectorField(
                  controller: _nameCtrl,
                  labelText: l10n.t('nav_medicines'),
                  hintText: 'Select (Napa, Seclo, Fexo...) or type name',
                  prefixIcon: Icons.medication_outlined,
                  pickerTitle: l10n.t('select_medicine'),
                  suggestions: medNames,
                  subtitles: medSubtitles,
                  validator: (v) =>
                      Validators.requiredField(v, l10n.t('nav_medicines')),
                  onSuggestionSelected: _applyPredefinedMedicine,
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<String>(
                  value: _categories.contains(_category) ? _category : 'Other',
                  decoration: InputDecoration(labelText: l10n.t('category')),
                  items: _categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _category = v);
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _dosageCtrl,
                        decoration: InputDecoration(labelText: l10n.t('dosage')),
                        validator: (v) =>
                            Validators.requiredField(v, l10n.t('dosage')),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: TextFormField(
                        controller: _durationCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            InputDecoration(labelText: l10n.t('duration_days')),
                        validator: (v) => Validators.positiveNumber(
                          v,
                          l10n.t('duration_days'),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _frequencyCtrl,
                  decoration: InputDecoration(labelText: l10n.t('frequency')),
                  validator: (v) =>
                      Validators.requiredField(v, l10n.t('frequency')),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  l10n.t('food_instruction'),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: _foodOptions.map((opt) {
                    final selected = _foodInstruction == opt;
                    return ChoiceChip(
                      label: Text(l10n.localizeFoodInstruction(opt)),
                      selected: selected,
                      selectedColor: AppColors.pillMintBg,
                      onSelected: (_) => setState(() => _foodInstruction = opt),
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  l10n.t('icon_style'),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: _iconOptions.map((type) {
                    final active = _iconType == type;
                    return GestureDetector(
                      onTap: () => setState(() => _iconType = type),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: active
                              ? AppColors.pillMintBg
                              : AppColors.iconContainer,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: active
                                ? AppColors.primaryGreen
                                : Colors.transparent,
                            width: 1.6,
                          ),
                        ),
                        child: MedicineIconArt(iconType: type, size: 34),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.t('reminder_times'),
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    TextButton.icon(
                      onPressed: _addTime,
                      icon: const Icon(Icons.add_alarm_rounded, size: 18),
                      label: Text(l10n.t('add_time')),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _times.asMap().entries.map((entry) {
                    final t = entry.value;
                    return InputChip(
                      label: Text(DateFormatters.time12h(t.hour, t.minute)),
                      backgroundColor: AppColors.mintSoft,
                      onDeleted: _times.length > 1
                          ? () => setState(() => _times.removeAt(entry.key))
                          : null,
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _descCtrl,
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
                      : Text(l10n.t('save_medicine')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
