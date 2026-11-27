import 'package:flutter/material.dart';

/// Complete English (en) & Bangla (bn) localization dictionary for MediFolder.
class AppLocalizations {
  final Locale locale;

  const AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        const AppLocalizations(Locale('en'));
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const supportedLocales = [
    Locale('en'),
    Locale('bn'),
  ];

  bool get isBangla => locale.languageCode == 'bn';

  String t(String key) {
    final map = isBangla ? _bn : _en;
    return map[key] ?? _en[key] ?? key;
  }

  String heyUser(String firstName) =>
      isBangla ? 'হ্যালো, $firstName' : 'Hey, $firstName';

  String localizeFoodInstruction(String value) {
    if (!isBangla) return value;
    return switch (value.toLowerCase()) {
      'before eating' => 'খাওয়ার আগে',
      'after eating' => 'খাওয়ার পরে',
      'with food' => 'খাবারের সাথে',
      _ => value,
    };
  }

  String localizeStatus(String status) {
    if (!isBangla) {
      return status[0].toUpperCase() + status.substring(1);
    }
    return switch (status.toLowerCase()) {
      'taken' => 'নেওয়া হয়েছে',
      'pending' => 'বাকি আছে',
      'skipped' => 'বাদ দেওয়া হয়েছে',
      'missed' => 'মিস হয়েছে',
      _ => status,
    };
  }

  static const Map<String, String> _en = {
    'app_name': 'MediAlert',
    'app_tagline': 'Personal Medical Records',
    'splash_subtitle': 'Your encrypted medical organizer & medication companion',
    'about_app': 'About MediAlert',
    'created_by': 'Created by',
    'developer_name': 'Syed Alauddin Shamim',
    'app_version': 'Version 1.0.0',
    'language': 'Language',
    'english': 'English',
    'bangla': 'বাংলা',
    'switch_language': 'Switch Language',

    // Navigation
    'nav_home': 'Home',
    'nav_calendar': 'Calendar',
    'nav_records': 'Records',
    'nav_medicines': 'Medicines',
    'nav_profile': 'Profile',

    // Onboarding
    'onb_title_1': 'Never Miss a Dose',
    'onb_desc_1':
        'Gentle daily reminders, before or after food notes, and one-tap tracking keep your medication routine effortless.',
    'onb_title_2': 'All Records in One Vault',
    'onb_desc_2':
        'Scan prescriptions and store lab reports securely with AES-256 encryption on your device.',
    'onb_title_3': 'Instant Search & Cloud Sync',
    'onb_desc_3':
        'Find any doctor, prescription, or test result in seconds—and restore seamlessly when switching devices.',
    'skip': 'Skip',
    'next': 'Next',
    'get_started': 'Get Started',

    // Auth
    'welcome_back': 'Welcome Back',
    'create_account': 'Create Account',
    'auth_subtitle_login': 'Sign in to access your encrypted medical vault',
    'auth_subtitle_register': 'Set up your personal MediAlert securely',
    'full_name': 'Full Name',
    'email': 'Email Address',
    'password': 'Password',
    'sign_in': 'Sign In',
    'register': 'Create Account',
    'no_account': "Don't have an account? Register",
    'have_account': 'Already have an account? Sign In',
    'unlock_biometrics': 'Unlock with Biometrics',
    'biometric_web_notice': 'Biometric lock is available on Android and iOS devices.',

    // Dashboard (Screen 1)
    'week': 'Week',
    'month': 'Month',
    'today_should_take': 'Today you should take:',
    'schedule_for_day': 'Schedule for selected day:',
    'no_meds_today': 'No medications scheduled',
    'no_meds_today_desc':
        'Tap the green + button below to add your first medication schedule.',
    'add_medicine': 'Add Medicine',
    'quick_records': 'Quick Access',
    'prescriptions': 'Prescriptions',
    'lab_reports': 'Lab Reports',
    'appointments': 'Appointments',
    'global_search': 'Global Search',
    'upcoming_appointment': 'Next Appointment',

    // Reminder (Screen 2)
    'its_time_to_take': "It's time to take",
    'mark_as_taken': 'Mark as Taken',
    'take_later': 'Take Later',
    'skip_dose': 'Skip Dose',
    'snoozed_msg': 'Reminder snoozed for 15 minutes',
    'dose_taken_msg': 'Marked as taken!',
    'dose_skipped_msg': 'Marked as skipped',

    // Library (Screen 3) & Selectors
    'search_hint': 'Search medicines, records, doctors...',
    'search': 'Search',
    'all_medicines': 'All Medicines',
    'all_records': 'All Records',
    'antibiotics': 'Antibiotics',
    'antihistamines': 'Antihistamines',
    'nsaid': 'NSAID',
    'gastric': 'Gastric',
    'ace': 'ACE',
    'diabetes': 'Diabetes',
    'vitamins': 'Vitamins',
    'select_hospital': 'Select Hospital / Clinic (Bangladesh)',
    'select_medicine': 'Select Medicine (Bangladesh)',
    'select_lab': 'Select Diagnostic Lab (Bangladesh)',
    'select_specialization': 'Select Specialization',

    // Medicine Details & Add/Edit
    'medicine_details': 'Medicine Details',
    'edit_medicine': 'Edit Medicine',
    'dosage': 'Dosage',
    'frequency': 'Frequency',
    'duration_days': 'Duration (days)',
    'food_instruction': 'Food Instruction',
    'reminder_times': 'Daily Reminder Times',
    'add_time': 'Add Time',
    'medication_history': 'Medication History',
    'save_medicine': 'Save Medicine',
    'delete': 'Delete',
    'cancel': 'Cancel',
    'confirm_delete': 'Delete Record?',
    'confirm_delete_msg': 'This encrypted record will be permanently removed.',
    'notes_description': 'Description / Notes',
    'category': 'Category',
    'icon_style': 'Medicine Icon',
    'trigger_reminder_preview': 'Open Reminder View',

    // Prescriptions & Lab Reports
    'add_prescription': 'Add Prescription',
    'add_lab_report': 'Add Lab Report',
    'doctor_name': 'Doctor Name',
    'hospital_clinic': 'Hospital / Clinic',
    'diagnosis': 'Diagnosis',
    'test_category': 'Test Category',
    'lab_name': 'Laboratory Name',
    'summary_result': 'Summary / Key Findings',
    'date': 'Date',
    'attach_document': 'Attach PDF or Image',
    'scan_camera': 'Scan with Camera',
    'choose_file': 'Choose PDF / Image',
    'document_attached': 'Encrypted document attached',
    'preview_document': 'Preview Document',
    'export_document': 'Export / Open File',
    'no_prescriptions': 'No prescriptions yet',
    'no_prescriptions_desc': 'Scan or upload prescriptions in PDF, JPG, or PNG format.',
    'no_lab_reports': 'No lab reports yet',
    'no_lab_reports_desc': 'Keep your blood tests, scans, and lab results organized here.',

    // Appointments
    'add_appointment': 'Add Appointment',
    'upcoming': 'Upcoming',
    'completed': 'Completed',
    'specialization': 'Specialization',
    'appointment_notes': 'Appointment Notes',
    'enable_reminder': 'Remind me 1 hour before',
    'mark_completed': 'Mark Completed',
    'no_appointments': 'No appointments scheduled',
    'no_appointments_desc': 'Track doctor visits and receive timely reminders.',

    // Quick Add Sheet
    'quick_add_title': 'Add to MediAlert',
    'quick_add_subtitle': 'Choose what you would like to organize',

    // Search
    'search_all_placeholder': 'Search prescriptions, medicines, labs, doctors...',
    'sort_newest': 'Newest first',
    'sort_oldest': 'Oldest first',
    'no_search_results': 'No matching records found',
    'no_search_results_desc': 'Try another keyword, doctor name, or category filter.',

    // Profile & Settings
    'profile_settings': 'Profile & Settings',
    'personal_info': 'Personal & Medical Info',
    'blood_group': 'Blood Group',
    'allergies': 'Allergies',
    'emergency_contact': 'Emergency Contact',
    'security_privacy': 'Security & Privacy',
    'biometric_lock': 'Biometric App Lock',
    'biometric_subtitle': 'Require fingerprint or Face ID to open MediAlert',
    'cloud_backup': 'Encrypted Cloud Backup',
    'auto_backup': 'Automatic Encrypted Backup',
    'auto_backup_subtitle': 'Sync encrypted vault automatically when online',
    'backup_now': 'Backup Now',
    'restore_backup': 'Restore Vault',
    'last_backup': 'Last encrypted backup',
    'never_backed_up': 'Not backed up yet',
    'sign_out': 'Sign Out',
    'save_profile': 'Save Profile',
    'backup_success': 'Encrypted cloud backup completed!',
    'restore_success': 'Vault restored & verified successfully!',
  };

  static const Map<String, String> _bn = {
    'app_name': 'মেডিঅ্যালার্ট',
    'app_tagline': 'ব্যক্তিগত মেডিকেল রেকর্ডস',
    'splash_subtitle': 'আপনার নিরাপদ মেডিকেল রেকর্ড ও ওষুধের রিমাইন্ডার সঙ্গী',
    'about_app': 'মেডিঅ্যালার্ট সম্পর্কে',
    'created_by': 'নির্মাতা',
    'developer_name': 'Syed Alauddin Shamim',
    'app_version': 'ভার্সন ১.০.০',
    'language': 'ভাষা',
    'english': 'English',
    'bangla': 'বাংলা',
    'switch_language': 'ভাষা পরিবর্তন করুন',

    // Navigation
    'nav_home': 'হোম',
    'nav_calendar': 'ক্যালেন্ডার',
    'nav_records': 'রেকর্ডস',
    'nav_medicines': 'ওষুধ',
    'nav_profile': 'প্রোফাইল',

    // Onboarding
    'onb_title_1': 'একটি ডোজও মিস করবেন না',
    'onb_desc_1':
        'প্রতিদিনের রিমাইন্ডার, খাওয়ার আগে বা পরের নির্দেশনা এবং এক ট্যাপেই ওষুধ খাওয়ার হিসাব রাখুন।',
    'onb_title_2': 'সব রেকর্ড এক নিরাপদ ভল্টে',
    'onb_desc_2':
        'প্রেসক্রিপশন স্ক্যান করুন এবং ল্যাব রিপোর্ট AES-256 এনক্রিপশনসহ নিরাপদে সংরক্ষণ করুন।',
    'onb_title_3': 'তাৎক্ষণিক অনুসন্ধান ও ক্লাউড ব্যাকআপ',
    'onb_desc_3':
        'যেকোনো ডাক্তার, প্রেসক্রিপশন বা রিপোর্ট মুহূর্তেই খুঁজুন এবং নতুন ফোনে সহজেই রিস্টোর করুন।',
    'skip': 'এড়িয়ে যান',
    'next': 'পরবর্তী',
    'get_started': 'শুরু করুন',

    // Auth
    'welcome_back': 'স্বাগতম',
    'create_account': 'অ্যাকাউন্ট তৈরি করুন',
    'auth_subtitle_login': 'আপনার নিরাপদ মেডিকেল ভল্টে প্রবেশ করতে সাইন ইন করুন',
    'auth_subtitle_register': 'আপনার ব্যক্তিগত মেডিঅ্যালার্ট অ্যাকাউন্ট সেট আপ করুন',
    'full_name': 'পূর্ণ নাম',
    'email': 'ইমেইল ঠিকানা',
    'password': 'পাসওয়ার্ড',
    'sign_in': 'সাইন ইন',
    'register': 'রেজিস্টার করুন',
    'no_account': 'অ্যাকাউন্ট নেই? রেজিস্টার করুন',
    'have_account': 'ইতিমধ্যে অ্যাকাউন্ট আছে? সাইন ইন করুন',
    'unlock_biometrics': 'বায়োমেট্রিক দিয়ে আনলক করুন',
    'biometric_web_notice': 'বায়োমেট্রিক লক শুধুমাত্র Android এবং iOS ডিভাইসে কাজ করে।',

    // Dashboard (Screen 1)
    'week': 'সপ্তাহ',
    'month': 'মাস',
    'today_should_take': 'আজ আপনার যে ওষুধগুলো খেতে হবে:',
    'schedule_for_day': 'নির্বাচিত দিনের সময়সূচি:',
    'no_meds_today': 'কোনো ওষুধের সময়সূচি নেই',
    'no_meds_today_desc':
        'নতুন ওষুধের সময়সূচি যোগ করতে নিচের সবুজ + বাটনে ট্যাপ করুন।',
    'add_medicine': 'ওষুধ যোগ করুন',
    'quick_records': 'দ্রুত অ্যাক্সেস',
    'prescriptions': 'প্রেসক্রিপশন',
    'lab_reports': 'ল্যাব রিপোর্ট',
    'appointments': 'অ্যাপয়েন্টমেন্ট',
    'global_search': 'সকল রেকর্ড খুঁজুন',
    'upcoming_appointment': 'পরবর্তী অ্যাপয়েন্টমেন্ট',

    // Reminder (Screen 2)
    'its_time_to_take': 'ওষুধ খাওয়ার সময় হয়েছে',
    'mark_as_taken': 'খেয়েছি হিসেবে চিহ্নিত করুন',
    'take_later': 'পরে খাবো',
    'skip_dose': 'ডোজ বাদ দিন',
    'snoozed_msg': '১৫ মিনিটের জন্য রিমাইন্ডার স্নুজ করা হয়েছে',
    'dose_taken_msg': 'ওষুধ নেওয়া হয়েছে হিসেবে সংরক্ষিত!',
    'dose_skipped_msg': 'ডোজ বাদ দেওয়া হয়েছে',

    // Library (Screen 3) & Selectors
    'search_hint': 'ওষুধ, রেকর্ড, ডাক্তার খুঁজুন...',
    'search': 'খুঁজুন',
    'all_medicines': 'সব ওষুধ',
    'all_records': 'সব রেকর্ড',
    'antibiotics': 'অ্যান্টিবায়োটিক',
    'antihistamines': 'অ্যান্টিহিস্টামিন',
    'nsaid': 'ব্যথানাশক',
    'gastric': 'গ্যাস্ট্রিক',
    'ace': 'প্রেশার (ACE)',
    'diabetes': 'ডায়াবেটিস',
    'vitamins': 'ভিটামিন',
    'select_hospital': 'হাসপাতাল / ক্লিনিক নির্বাচন করুন',
    'select_medicine': 'ওষুধ নির্বাচন করুন (বাংলাদেশ)',
    'select_lab': 'ডায়াগনস্টিক ল্যাব নির্বাচন করুন',
    'select_specialization': 'বিশেষজ্ঞতা নির্বাচন করুন',

    // Medicine Details & Add/Edit
    'medicine_details': 'ওষুধের বিস্তারিত',
    'edit_medicine': 'ওষুধ সম্পাদনা',
    'dosage': 'ডোজ / পরিমাণ',
    'frequency': 'কতবার খাবেন',
    'duration_days': 'মেয়াদ (দিন)',
    'food_instruction': 'খাবারের নির্দেশনা',
    'reminder_times': 'প্রতিদিনের রিমাইন্ডার সময়',
    'add_time': 'সময় যোগ করুন',
    'medication_history': 'ওষুধ খাওয়ার ইতিহাস',
    'save_medicine': 'ওষুধ সংরক্ষণ করুন',
    'delete': 'মুছে ফেলুন',
    'cancel': 'বাতিল',
    'confirm_delete': 'রেকর্ড মুছে ফেলবেন?',
    'confirm_delete_msg': 'এই এনক্রিপ্টেড রেকর্ডটি স্থায়ীভাবে মুছে যাবে।',
    'notes_description': 'বিবরণ / নোট',
    'category': 'ক্যাটাগরি',
    'icon_style': 'ওষুধের আইকন',
    'trigger_reminder_preview': 'রিমাইন্ডার স্ক্রিন দেখুন',

    // Prescriptions & Lab Reports
    'add_prescription': 'প্রেসক্রিপশন যোগ করুন',
    'add_lab_report': 'ল্যাব রিপোর্ট যোগ করুন',
    'doctor_name': 'ডাক্তারের নাম',
    'hospital_clinic': 'হাসপাতাল / ক্লিনিক',
    'diagnosis': 'রোগ নির্ণয় (Diagnosis)',
    'test_category': 'টেস্ট ক্যাটাগরি',
    'lab_name': 'ল্যাবরেটরির নাম',
    'summary_result': 'রিপোর্টের সারাংশ',
    'date': 'তারিখ',
    'attach_document': 'PDF বা ছবি সংযুক্ত করুন',
    'scan_camera': 'ক্যামেরা দিয়ে স্ক্যান করুন',
    'choose_file': 'PDF / ছবি নির্বাচন করুন',
    'document_attached': 'এনক্রিপ্টেড ডকুমেন্ট সংযুক্ত হয়েছে',
    'preview_document': 'ডকুমেন্ট দেখুন',
    'export_document': 'ফাইল খুলুন / এক্সপোর্ট',
    'no_prescriptions': 'কোনো প্রেসক্রিপশন নেই',
    'no_prescriptions_desc': 'PDF, JPG বা PNG ফরম্যাটে প্রেসক্রিপশন স্ক্যান বা আপলোড করুন।',
    'no_lab_reports': 'কোনো ল্যাব রিপোর্ট নেই',
    'no_lab_reports_desc': 'আপনার ব্লাড টেস্ট ও সকল ল্যাব রিপোর্ট এখানে গুছিয়ে রাখুন।',

    // Appointments
    'add_appointment': 'অ্যাপয়েন্টমেন্ট যোগ করুন',
    'upcoming': 'আসন্ন',
    'completed': 'সম্পন্ন',
    'specialization': 'বিশেষজ্ঞতা',
    'appointment_notes': 'অ্যাপয়েন্টমেন্ট নোট',
    'enable_reminder': '১ ঘণ্টা আগে রিমাইন্ডার দিন',
    'mark_completed': 'সম্পন্ন হিসেবে চিহ্নিত করুন',
    'no_appointments': 'কোনো অ্যাপয়েন্টমেন্ট নেই',
    'no_appointments_desc': 'ডাক্তারের ভিজিট ও রিমাইন্ডার এখানে সংরক্ষণ করুন।',

    // Quick Add Sheet
    'quick_add_title': 'মেডিঅ্যালার্টে যোগ করুন',
    'quick_add_subtitle': 'আপনি কী সংরক্ষণ করতে চান তা নির্বাচন করুন',

    // Search
    'search_all_placeholder': 'প্রেসক্রিপশন, ওষুধ, ল্যাব, ডাক্তার খুঁজুন...',
    'sort_newest': 'নতুন থেকে পুরাতন',
    'sort_oldest': 'পুরাতন থেকে নতুন',
    'no_search_results': 'কোনো মিল পাওয়া যায়নি',
    'no_search_results_desc': 'অন্য কোনো শব্দ, ডাক্তারের নাম বা ক্যাটাগরি দিয়ে চেষ্টা করুন।',

    // Profile & Settings
    'profile_settings': 'প্রোফাইল ও সেটিংস',
    'personal_info': 'ব্যক্তিগত ও মেডিকেল তথ্য',
    'blood_group': 'রক্তের গ্রুপ',
    'allergies': 'অ্যালার্জি',
    'emergency_contact': 'জরুরি যোগাযোগ',
    'security_privacy': 'নিরাপত্তা ও গোপনীয়তা',
    'biometric_lock': 'বায়োমেট্রিক অ্যাপ লক',
    'biometric_subtitle': 'মেডিঅ্যালার্ট খুলতে ফিঙ্গারপ্রিন্ট বা ফেস আইডি ব্যবহার করুন',
    'cloud_backup': 'এনক্রিপ্টেড ক্লাউড ব্যাকআপ',
    'auto_backup': 'স্বয়ংক্রিয় ক্লাউড ব্যাকআপ',
    'auto_backup_subtitle': 'অনলাইনে থাকলে স্বয়ংক্রিয়ভাবে নিরাপদ ব্যাকআপ নিন',
    'backup_now': 'এখনই ব্যাকআপ নিন',
    'restore_backup': 'ভল্ট রিস্টোর করুন',
    'last_backup': 'সর্বশেষ ব্যাকআপ',
    'never_backed_up': 'এখনো ব্যাকআপ নেওয়া হয়নি',
    'sign_out': 'সাইন আউট',
    'save_profile': 'প্রোফাইল সংরক্ষণ করুন',
    'backup_success': 'এনক্রিপ্টেড ক্লাউড ব্যাকআপ সম্পন্ন হয়েছে!',
    'restore_success': 'ভল্ট সফলভাবে রিস্টোর ও যাচাই করা হয়েছে!',
  };
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'bn'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async => AppLocalizations(locale);

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) => false;
}
