import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../core/utils/date_formatters.dart';
import '../data/database/database_helper.dart';
import '../data/models/appointment_model.dart';
import '../data/models/backup_metadata_model.dart';
import '../data/models/lab_report_model.dart';
import '../data/models/medicine_model.dart';
import '../data/models/prescription_model.dart';
import '../data/models/user_model.dart';
import '../data/repositories/appointment_repository.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/lab_report_repository.dart';
import '../data/repositories/medicine_repository.dart';
import '../data/repositories/prescription_repository.dart';
import '../data/repositories/search_repository.dart';
import '../data/services/biometric_service.dart';
import '../data/services/cloud_backup_service.dart';
import '../data/services/document_storage_service.dart';
import '../data/services/encryption_service.dart';
import '../data/services/notification_service.dart';

/// Central application state controller coordinating SQLite repositories on mobile
/// and a full interactive in-memory fallback on Flutter Web (Chrome/Edge preview).
class AppController extends ChangeNotifier {
  late final EncryptionService encryptionService;
  late final DatabaseHelper dbHelper;
  late final NotificationService notificationService;
  late final BiometricService biometricService;
  late final DocumentStorageService documentStorageService;
  late final CloudBackupService cloudBackupService;

  late final AuthRepository authRepo;
  late final MedicineRepository medicineRepo;
  late final PrescriptionRepository prescriptionRepo;
  late final LabReportRepository labReportRepo;
  late final AppointmentRepository appointmentRepo;
  late final SearchRepository searchRepo;

  // Web-only in-memory stores so every feature works in Chrome/Edge preview
  final Map<String, UserModel> _webUsers = {};
  final List<MedicationScheduleModel> _webSchedules = [];
  final List<MedicationLogModel> _webLogs = [];
  static const _uuid = Uuid();

  UserModel? currentUser;
  Locale locale = const Locale('en');
  bool isInitialized = false;
  bool isLoading = false;
  bool seenOnboarding = false;
  DateTime selectedDate = DateTime.now();

  List<MedicineModel> medicines = [];
  List<ScheduledDoseItem> scheduledDoses = [];
  Map<String, bool> weekCompletion = {};
  List<PrescriptionModel> prescriptions = [];
  List<LabReportModel> labReports = [];
  List<AppointmentModel> appointments = [];
  List<BackupMetadataModel> backupHistory = [];

  AppController() {
    encryptionService = EncryptionService();
    dbHelper = DatabaseHelper(encryptionService);
    notificationService = NotificationService();
    biometricService = BiometricService();
    documentStorageService = DocumentStorageService(encryptionService);
    cloudBackupService = CloudBackupService(dbHelper, encryptionService);

    authRepo = AuthRepository(dbHelper, encryptionService);
    medicineRepo = MedicineRepository(dbHelper, notificationService);
    prescriptionRepo = PrescriptionRepository(dbHelper, documentStorageService);
    labReportRepo = LabReportRepository(dbHelper, documentStorageService);
    appointmentRepo = AppointmentRepository(dbHelper, notificationService);
    searchRepo = SearchRepository(dbHelper);
  }

  Future<void> initialize() async {
    if (kIsWeb) {
      isInitialized = true;
      notifyListeners();
      return;
    }
    await notificationService.initialize();
    seenOnboarding = await authRepo.hasSeenOnboarding();
    final savedLang = await authRepo.getSavedLocaleCode();
    locale = Locale(savedLang);
    currentUser = await authRepo.getCurrentUser();
    if (currentUser != null) {
      await refreshAllData();
    }
    isInitialized = true;
    notifyListeners();
  }

  Future<void> setLocale(String languageCode) async {
    if (!['en', 'bn'].contains(languageCode)) return;
    locale = Locale(languageCode);
    if (!kIsWeb) {
      await authRepo.saveLocaleCode(languageCode);
    }
    notifyListeners();
  }

  Future<void> toggleLanguage() async {
    await setLocale(locale.languageCode == 'en' ? 'bn' : 'en');
  }

  Future<void> completeOnboarding() async {
    if (!kIsWeb) {
      await authRepo.markOnboardingSeen();
    }
    seenOnboarding = true;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    isLoading = true;
    notifyListeners();
    try {
      if (kIsWeb) {
        final key = email.trim().toLowerCase();
        final existing = _webUsers[key];
        if (existing == null) {
          throw Exception('No account found for this email. Please register first.');
        }
        if (existing.passwordHash != encryptionService.hashPassword(password, key)) {
          throw Exception('Incorrect password. Please try again.');
        }
        currentUser = existing;
        _rebuildWebDashboard();
      } else {
        currentUser = await authRepo.login(email: email, password: password);
        await notificationService.requestPermission();
        await refreshAllData();
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> register(String fullName, String email, String password) async {
    isLoading = true;
    notifyListeners();
    try {
      if (kIsWeb) {
        final key = email.trim().toLowerCase();
        final user = UserModel(
          id: _uuid.v4(),
          fullName: fullName.trim(),
          email: key,
          passwordHash: encryptionService.hashPassword(password, key),
          createdAt: DateTime.now(),
        );
        _webUsers[key] = user;
        currentUser = user;
        _seedWebData(user.id);
        _rebuildWebDashboard();
      } else {
        currentUser = await authRepo.register(
          fullName: fullName,
          email: email,
          password: password,
        );
        await notificationService.requestPermission();
        await refreshAllData();
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    if (!kIsWeb) {
      await authRepo.logout();
    }
    currentUser = null;
    medicines = [];
    scheduledDoses = [];
    weekCompletion = {};
    prescriptions = [];
    labReports = [];
    appointments = [];
    backupHistory = [];
    notifyListeners();
  }

  Future<void> selectDate(DateTime date) async {
    selectedDate = DateTime(date.year, date.month, date.day);
    if (kIsWeb) {
      _rebuildWebDashboard();
      notifyListeners();
      return;
    }
    if (currentUser != null) {
      scheduledDoses = await medicineRepo.getScheduledDosesForDate(
        currentUser!.id,
        selectedDate,
      );
      await _refreshWeekCompletion();
    }
    notifyListeners();
  }

  Future<void> refreshAllData() async {
    final user = currentUser;
    if (user == null) return;
    if (kIsWeb) {
      _rebuildWebDashboard();
      notifyListeners();
      return;
    }
    medicines = await medicineRepo.getMedicines(user.id);
    scheduledDoses =
        await medicineRepo.getScheduledDosesForDate(user.id, selectedDate);
    await _refreshWeekCompletion();
    prescriptions = await prescriptionRepo.getPrescriptions(user.id);
    labReports = await labReportRepo.getLabReports(user.id);
    appointments = await appointmentRepo.getAppointments(user.id);
    backupHistory = await cloudBackupService.getBackupHistory(user.id);
    notifyListeners();
  }

  Future<void> _refreshWeekCompletion() async {
    final user = currentUser;
    if (user == null) return;
    final startOfWeek =
        selectedDate.subtract(Duration(days: selectedDate.weekday % 7));
    final days = List.generate(7, (i) => startOfWeek.add(Duration(days: i)));
    weekCompletion = await medicineRepo.getWeekCompletionMap(user.id, days);
  }

  Future<List<MedicationScheduleModel>> getSchedulesForMedicine(
      String medicineId) async {
    if (kIsWeb) {
      return _webSchedules.where((s) => s.medicineId == medicineId).toList();
    }
    return medicineRepo.getSchedulesForMedicine(medicineId);
  }

  Future<List<MedicationLogModel>> getHistoryForMedicine(
      String medicineId) async {
    if (kIsWeb) {
      return _webLogs.where((l) => l.medicineId == medicineId).toList();
    }
    return medicineRepo.getHistoryForMedicine(medicineId);
  }

  Future<List<UniversalSearchResult>> searchAll({
    required String query,
    SearchRecordType? filterType,
    bool newestFirst = true,
  }) async {
    final user = currentUser;
    if (user == null) return [];
    if (!kIsWeb) {
      return searchRepo.searchAll(
        userId: user.id,
        query: query,
        filterType: filterType,
        newestFirst: newestFirst,
      );
    }

    final q = query.trim().toLowerCase();
    final results = <UniversalSearchResult>[];

    if (filterType == null || filterType == SearchRecordType.medicine) {
      for (final m in medicines) {
        if (q.isEmpty ||
            m.name.toLowerCase().contains(q) ||
            m.category.toLowerCase().contains(q) ||
            m.description.toLowerCase().contains(q)) {
          results.add(UniversalSearchResult(
            id: m.id,
            type: SearchRecordType.medicine,
            title: m.name,
            subtitle: '${m.dosage} • ${m.foodInstruction}',
            category: m.category,
            date: m.startDate,
          ));
        }
      }
    }
    if (filterType == null || filterType == SearchRecordType.prescription) {
      for (final p in prescriptions) {
        if (q.isEmpty ||
            p.title.toLowerCase().contains(q) ||
            p.doctorName.toLowerCase().contains(q) ||
            p.hospitalClinic.toLowerCase().contains(q) ||
            p.diagnosis.toLowerCase().contains(q)) {
          results.add(UniversalSearchResult(
            id: p.id,
            type: SearchRecordType.prescription,
            title: p.title,
            subtitle: '${p.doctorName} • ${p.hospitalClinic}',
            category: p.category,
            date: p.date,
          ));
        }
      }
    }
    if (filterType == null || filterType == SearchRecordType.labReport) {
      for (final r in labReports) {
        if (q.isEmpty ||
            r.title.toLowerCase().contains(q) ||
            r.labName.toLowerCase().contains(q) ||
            r.testCategory.toLowerCase().contains(q)) {
          results.add(UniversalSearchResult(
            id: r.id,
            type: SearchRecordType.labReport,
            title: r.title,
            subtitle: '${r.labName} • ${r.summaryResult ?? r.testCategory}',
            category: r.testCategory,
            date: r.testDate,
          ));
        }
      }
    }
    if (filterType == null || filterType == SearchRecordType.appointment) {
      for (final a in appointments) {
        if (q.isEmpty ||
            a.doctorName.toLowerCase().contains(q) ||
            a.specialization.toLowerCase().contains(q) ||
            a.clinic.toLowerCase().contains(q)) {
          results.add(UniversalSearchResult(
            id: a.id,
            type: SearchRecordType.appointment,
            title: a.doctorName,
            subtitle: '${a.specialization} • ${a.clinic}',
            category: a.specialization,
            date: a.dateTime,
          ));
        }
      }
    }

    results.sort(
      (a, b) => newestFirst ? b.date.compareTo(a.date) : a.date.compareTo(b.date),
    );
    return results;
  }

  Future<void> saveMedicine(MedicineModel medicine, List<TimeOfDay> times) async {
    if (kIsWeb) {
      medicines.removeWhere((m) => m.id == medicine.id);
      medicines.add(medicine);
      _webSchedules.removeWhere((s) => s.medicineId == medicine.id);
      for (int i = 0; i < times.length; i++) {
        _webSchedules.add(MedicationScheduleModel(
          id: _uuid.v4(),
          medicineId: medicine.id,
          hour: times[i].hour,
          minute: times[i].minute,
          notificationId: 1000 + i,
        ));
      }
      _rebuildWebDashboard();
      notifyListeners();
      return;
    }
    await medicineRepo.saveMedicineWithSchedules(
      medicine: medicine,
      reminderTimes: times,
    );
    await refreshAllData();
  }

  Future<void> markDoseStatus(
    ScheduledDoseItem item,
    MedicationStatus status,
  ) async {
    if (kIsWeb) {
      final dateStr = DateFormatters.isoDate(selectedDate);
      _webLogs.removeWhere(
        (l) => l.scheduleId == item.schedule.id && l.scheduledDate == dateStr,
      );
      _webLogs.add(MedicationLogModel(
        id: _uuid.v4(),
        medicineId: item.medicine.id,
        scheduleId: item.schedule.id,
        scheduledDate: dateStr,
        status: status,
        actionTime: DateTime.now(),
      ));
      _rebuildWebDashboard();
      notifyListeners();
      return;
    }
    await medicineRepo.logDoseStatus(
      medicineId: item.medicine.id,
      scheduleId: item.schedule.id,
      date: selectedDate,
      status: status,
    );
    await refreshAllData();
  }

  Future<void> snoozeDose(ScheduledDoseItem item) async {
    if (kIsWeb) return;
    await medicineRepo.snoozeDose(item);
  }

  Future<void> deleteMedicine(String medicineId) async {
    if (kIsWeb) {
      medicines.removeWhere((m) => m.id == medicineId);
      _webSchedules.removeWhere((s) => s.medicineId == medicineId);
      _webLogs.removeWhere((l) => l.medicineId == medicineId);
      _rebuildWebDashboard();
      notifyListeners();
      return;
    }
    await medicineRepo.deleteMedicine(medicineId);
    await refreshAllData();
  }

  Future<void> savePrescription(PrescriptionModel prescription) async {
    if (kIsWeb) {
      prescriptions.removeWhere((p) => p.id == prescription.id);
      prescriptions.insert(0, prescription);
      notifyListeners();
      return;
    }
    await prescriptionRepo.savePrescription(prescription);
    await refreshAllData();
  }

  Future<void> deletePrescription(PrescriptionModel prescription) async {
    if (kIsWeb) {
      await documentStorageService.deleteEncryptedFile(prescription.encryptedFilePath);
      prescriptions.removeWhere((p) => p.id == prescription.id);
      notifyListeners();
      return;
    }
    await prescriptionRepo.deletePrescription(prescription);
    await refreshAllData();
  }

  Future<void> saveLabReport(LabReportModel report) async {
    if (kIsWeb) {
      labReports.removeWhere((r) => r.id == report.id);
      labReports.insert(0, report);
      notifyListeners();
      return;
    }
    await labReportRepo.saveLabReport(report);
    await refreshAllData();
  }

  Future<void> deleteLabReport(LabReportModel report) async {
    if (kIsWeb) {
      await documentStorageService.deleteEncryptedFile(report.encryptedFilePath);
      labReports.removeWhere((r) => r.id == report.id);
      notifyListeners();
      return;
    }
    await labReportRepo.deleteLabReport(report);
    await refreshAllData();
  }

  Future<void> saveAppointment(AppointmentModel appointment) async {
    if (kIsWeb) {
      appointments.removeWhere((a) => a.id == appointment.id);
      appointments.insert(0, appointment);
      notifyListeners();
      return;
    }
    await appointmentRepo.saveAppointment(appointment);
    await refreshAllData();
  }

  Future<void> toggleAppointmentCompleted(AppointmentModel appointment) async {
    if (kIsWeb) {
      final idx = appointments.indexWhere((a) => a.id == appointment.id);
      if (idx != -1) {
        appointments[idx] =
            appointment.copyWith(isCompleted: !appointment.isCompleted);
        notifyListeners();
      }
      return;
    }
    await appointmentRepo.toggleCompleted(appointment);
    await refreshAllData();
  }

  Future<void> deleteAppointment(AppointmentModel appointment) async {
    if (kIsWeb) {
      appointments.removeWhere((a) => a.id == appointment.id);
      notifyListeners();
      return;
    }
    await appointmentRepo.deleteAppointment(appointment);
    await refreshAllData();
  }

  Future<void> updateProfile(UserModel updated) async {
    if (kIsWeb) {
      currentUser = updated;
      _webUsers[updated.email] = updated;
      notifyListeners();
      return;
    }
    currentUser = await authRepo.updateUser(updated);
    notifyListeners();
  }

  Future<BackupMetadataModel> runEncryptedBackup({String mode = 'manual'}) async {
    final user = currentUser!;
    if (kIsWeb) {
      final meta = BackupMetadataModel(
        id: _uuid.v4(),
        userId: user.id,
        timestamp: DateTime.now(),
        status: 'completed',
        mode: mode,
        recordCount: medicines.length +
            prescriptions.length +
            labReports.length +
            appointments.length,
        checksumSha256:
            encryptionService.sha256Checksum(DateTime.now().toIso8601String()),
        encryptedArchivePath: 'web_memory_vault',
      );
      backupHistory.insert(0, meta);
      notifyListeners();
      return meta;
    }
    final meta = await cloudBackupService.createEncryptedBackup(
      userId: user.id,
      mode: mode,
    );
    backupHistory = await cloudBackupService.getBackupHistory(user.id);
    notifyListeners();
    return meta;
  }

  Future<int> restoreEncryptedBackup() async {
    final user = currentUser!;
    if (kIsWeb) {
      return medicines.length + prescriptions.length + labReports.length;
    }
    final count = await cloudBackupService.restoreLatestBackup(user.id);
    await refreshAllData();
    return count;
  }

  void _seedWebData(String userId) {
    final now = DateTime.now();
    final yesterdayStr =
        DateFormatters.isoDate(now.subtract(const Duration(days: 1)));

    medicines = [
      MedicineModel(
        id: 'med_napa_$userId',
        userId: userId,
        name: 'Napa',
        category: 'NSAID',
        dosage: '1 tablet (500mg)',
        frequency: 'Daily',
        durationDays: 14,
        foodInstruction: 'After eating',
        description:
            'Paracetamol 500mg (Beximco) for fever and mild-to-moderate pain relief.',
        iconType: 'tablet',
        startDate: now.subtract(const Duration(days: 5)),
      ),
      MedicineModel(
        id: 'med_seclo_$userId',
        userId: userId,
        name: 'Seclo',
        category: 'Gastric',
        dosage: '1 capsule (20mg)',
        frequency: 'Daily',
        durationDays: 30,
        foodInstruction: 'Before eating',
        description:
            'Omeprazole 20mg (Square) proton pump inhibitor for acidity and GERD.',
        iconType: 'capsule',
        startDate: now.subtract(const Duration(days: 4)),
      ),
      MedicineModel(
        id: 'med_fexo_$userId',
        userId: userId,
        name: 'Fexo',
        category: 'Antihistamine',
        dosage: '1 tablet (120mg)',
        frequency: 'Daily',
        durationDays: 14,
        foodInstruction: 'After eating',
        description:
            'Non-drowsy Fexofenadine 120mg (Square) for seasonal allergies.',
        iconType: 'blister',
        startDate: now.subtract(const Duration(days: 4)),
      ),
      MedicineModel(
        id: 'med_moxacil_$userId',
        userId: userId,
        name: 'Moxacil',
        category: 'Antibiotic',
        dosage: '1 capsule (500mg)',
        frequency: 'Twice daily',
        durationDays: 7,
        foodInstruction: 'After eating',
        description:
            'Amoxicillin 500mg (Square) broad-spectrum penicillin antibiotic.',
        iconType: 'bottle',
        startDate: now.subtract(const Duration(days: 2)),
      ),
      MedicineModel(
        id: 'med_osartil_$userId',
        userId: userId,
        name: 'Osartil',
        category: 'ACE',
        dosage: '50mg',
        frequency: 'Daily',
        durationDays: 90,
        foodInstruction: 'After eating',
        description:
            'Losartan Potassium 50mg (Incepta) for healthy blood pressure control.',
        iconType: 'tablet',
        startDate: now.subtract(const Duration(days: 10)),
      ),
    ];

    _webSchedules
      ..clear()
      ..addAll([
        MedicationScheduleModel(
          id: 'sch_seclo_$userId',
          medicineId: 'med_seclo_$userId',
          hour: 8,
          minute: 0,
          notificationId: 1001,
        ),
        MedicationScheduleModel(
          id: 'sch_fexo_$userId',
          medicineId: 'med_fexo_$userId',
          hour: 10,
          minute: 0,
          notificationId: 1002,
        ),
        MedicationScheduleModel(
          id: 'sch_moxacil_$userId',
          medicineId: 'med_moxacil_$userId',
          hour: 13,
          minute: 30,
          notificationId: 1003,
        ),
        MedicationScheduleModel(
          id: 'sch_osartil_$userId',
          medicineId: 'med_osartil_$userId',
          hour: 20,
          minute: 0,
          notificationId: 1004,
        ),
      ]);

    _webLogs.clear();
    for (final sch in _webSchedules) {
      _webLogs.add(MedicationLogModel(
        id: _uuid.v4(),
        medicineId: sch.medicineId,
        scheduleId: sch.id,
        scheduledDate: yesterdayStr,
        status: MedicationStatus.taken,
        actionTime: now.subtract(const Duration(days: 1)),
      ));
    }

    prescriptions = [
      PrescriptionModel(
        id: _uuid.v4(),
        userId: userId,
        title: 'Seasonal Allergy & Gastric Plan',
        doctorName: 'Dr. Mahmudul Hasan',
        hospitalClinic: 'Square Hospitals Ltd., Dhaka',
        diagnosis: 'Allergic Rhinitis & Acidity',
        category: 'Antihistamine',
        date: now.subtract(const Duration(days: 4)),
        notes: 'Take Seclo 20mg before breakfast and Fexo 120mg after dinner.',
      ),
      PrescriptionModel(
        id: _uuid.v4(),
        userId: userId,
        title: 'Cardiovascular Maintenance Rx',
        doctorName: 'Dr. Farhana Rahman',
        hospitalClinic: 'Evercare Hospital Chattogram',
        diagnosis: 'Mild Hypertension',
        category: 'Cardiology',
        date: now.subtract(const Duration(days: 12)),
        notes: 'Continue Osartil 50mg nightly; check blood pressure twice weekly.',
      ),
    ];

    labReports = [
      LabReportModel(
        id: _uuid.v4(),
        userId: userId,
        title: 'Complete Blood Count (CBC)',
        testCategory: 'Blood Test',
        labName: 'Popular Diagnostic Centre',
        testDate: now.subtract(const Duration(days: 6)),
        summaryResult: 'All markers within normal reference range',
        notes: 'Hemoglobin 13.8 g/dL, WBC 6.4 K/uL, Platelets 245 K/uL.',
      ),
      LabReportModel(
        id: _uuid.v4(),
        userId: userId,
        title: 'Lipid Panel & Metabolic Screen',
        testCategory: 'Biochemistry',
        labName: 'Chevron Clinical Laboratory',
        testDate: now.subtract(const Duration(days: 20)),
        summaryResult: 'LDL 98 mg/dL • HDL 62 mg/dL • Fasting Glucose 91 mg/dL',
        notes: 'Follow-up recheck recommended in 6 months.',
      ),
    ];

    appointments = [
      AppointmentModel(
        id: _uuid.v4(),
        userId: userId,
        doctorName: 'Dr. Farhana Rahman',
        specialization: 'Cardiology',
        clinic: 'Evercare Hospital Chattogram',
        dateTime: now.add(const Duration(days: 3, hours: 2)),
        notes: 'Bring recent blood pressure log and CBC report.',
      ),
      AppointmentModel(
        id: _uuid.v4(),
        userId: userId,
        doctorName: 'Dr. Mahmudul Hasan',
        specialization: 'Internal Medicine',
        clinic: 'Square Hospitals Ltd., Dhaka',
        dateTime: now.subtract(const Duration(days: 14)),
        notes: 'Annual wellness exam completed; renewed prescriptions.',
        isCompleted: true,
      ),
    ];
  }

  void _rebuildWebDashboard() {
    final dateStr = DateFormatters.isoDate(selectedDate);
    final items = <ScheduledDoseItem>[];
    for (final med in medicines) {
      final schList = _webSchedules.where((s) => s.medicineId == med.id);
      for (final sch in schList) {
        final match = _webLogs.where(
          (l) => l.scheduleId == sch.id && l.scheduledDate == dateStr,
        );
        items.add(ScheduledDoseItem(
          medicine: med,
          schedule: sch,
          status: match.isNotEmpty ? match.first.status : MedicationStatus.pending,
          takenAt: match.isNotEmpty ? match.first.actionTime : null,
        ));
      }
    }
    items.sort((a, b) =>
        (a.schedule.hour * 60 + a.schedule.minute)
            .compareTo(b.schedule.hour * 60 + b.schedule.minute));
    scheduledDoses = items;

    // Dynamically recompute weekCompletion map for the visible 7-day strip
    final startOfWeek =
        selectedDate.subtract(Duration(days: selectedDate.weekday % 7));
    final map = <String, bool>{};
    for (int i = 0; i < 7; i++) {
      final d = startOfWeek.add(Duration(days: i));
      final key = DateFormatters.isoDate(d);
      if (_webSchedules.isEmpty) {
        map[key] = false;
      } else {
        map[key] = _webSchedules.every((sch) => _webLogs.any(
              (l) =>
                  l.scheduleId == sch.id &&
                  l.scheduledDate == key &&
                  l.status == MedicationStatus.taken,
            ));
      }
    }
    weekCompletion = map;
  }
}

/// Lightweight InheritedNotifier scope so any screen can access AppController cleanly.
class AppScope extends InheritedNotifier<AppController> {
  const AppScope({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in widget tree');
    return scope!.notifier!;
  }
}
