# MediAlert – Personal Medical Records (Flutter)

**Created by Syed Alauddin Shamim**

A clean, mint-green personal medical records and medication organizer built with Flutter, Dart, Material Design 3, encrypted SQLite (`sqflite_sqlcipher`), AES-256 document storage, local recurring notifications, biometric app lock, encrypted cloud backup/restore, Bangladesh hospital/lab/medicine catalogs, and full **English & Bangla (বাংলা)** live language switching.

## Included Features
- **Reference-Faithful UI**: Soft mint-green gradients, rounded white cards, pastel category badges, hand-drawn dashboard underline, hand-drawn oval filter tabs, centered translucent bell reminder screen, and floating emerald-green `+` action button.
- **English & Bangla (`EN | বাংলা`) Switch**: Instant, persisted bilingual switching available in Onboarding, Login/Register, Navigation Drawer, and Profile & Settings.
- **Bangladesh Predefined Selectors**: Searchable Bangladesh hospitals, clinics, diagnostic labs, and commonly prescribed medicines with smart auto-fill and instant free-text fallback.
- **5 Core Modules**: Prescription Storage, Medicine Reminders, Lab Report Organization, Appointment History, and Universal Global Search.
- **Normalized Encrypted SQLite Schema**: 10 tables with foreign keys, query indexes, SQLCipher encryption on Android/iOS, and a full interactive in-memory preview fallback on Flutter Web.

## Quick Start
```powershell
Expand-Archive -Path medialert_app.zip -DestinationPath . -Force
cd medialert
flutter create .
flutter pub get
flutter run -d chrome
```
