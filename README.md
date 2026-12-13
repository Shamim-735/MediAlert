# MediAlert

<p align="center">
  <img src="assets/icon/app_icon.png" alt="MediAlert app icon" width="180">
</p>

<h1 align="center">MediAlert</h1>

<p align="center">
  <strong>Your personal health companion for medicines, appointments, prescriptions, and medical records.</strong>
</p>

<p align="center">
  Built with <strong>Flutter</strong> • Available in <strong>English &amp; বাংলা</strong> • Designed for <strong>everyday health management</strong>
</p>

> **Created by Syed Alauddin Shamim**

MediAlert is a clean, privacy-focused medical records and medication management app. It helps users track daily medicines, receive reminders, store prescriptions and reports, manage appointments, and organize health information in one secure place.

---

## Highlights

- **Smart medication calendar** with scheduled, taken, skipped, and upcoming doses
- **Dose reminders** with take-now, skip-dose, and take-later actions
- **Secure records** for prescriptions, lab reports, and appointment history
- **Universal search** across medicines and medical records
- **Medicine organization** with categories, dosage, timing, and instructions
- **English and Bangla interface** with instant language switching
- **Biometric app lock** with fingerprint or Face ID
- **Encrypted local storage** and encrypted cloud backup/restore
- **Bangladesh-focused catalogs** for hospitals, labs, clinics, and medicines

---

## App Screens

<table align="center">
  <tr>
    <td align="center" width="33%">
      <img src="assets/screenshots/dose-reminder.png" alt="Medicine dose reminder" width="220"><br>
      <strong>Medicine Reminders</strong>
    </td>
    <td align="center" width="33%">
      <img src="assets/screenshots/calendar.png" alt="Medicine calendar" width="220"><br>
      <strong>Medicine Calendar</strong>
    </td>
    <td align="center" width="33%">
      <img src="assets/screenshots/medicines.png" alt="Medicine library" width="220"><br>
      <strong>Medicine Library</strong>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="assets/screenshots/create-account.png" alt="Create account" width="220"><br>
      <strong>Create Account</strong>
    </td>
    <td align="center" width="33%">
      <img src="assets/screenshots/security-profile.png" alt="Security and profile settings" width="220"><br>
      <strong>Security &amp; Backup</strong>
    </td>
    <td align="center" width="33%">
      <img src="assets/icon/app_icon.png" alt="MediAlert app logo" width="220"><br>
      <strong>MediAlert Brand</strong>
    </td>
  </tr>
</table>

---

## Core Features

| Area | What MediAlert does |
|---|---|
| **Medicines** | Schedule doses, track medicines, filter categories, and view dosage details |
| **Calendar** | Organize appointments and medication activity by day |
| **Records** | Store prescriptions and medical reports in a structured records system |
| **Appointments** | Keep appointment history and upcoming plans in one place |
| **Search** | Find medicine and health records quickly |
| **Security** | Lock access with biometrics and protect stored data |
| **Backup** | Create or restore encrypted backups |
| **Localization** | Switch live between English and Bangla |

---

## Technology

- **Framework:** Flutter
- **Language:** Dart
- **Platform Support:** Android, iOS, Web, Windows, macOS, and Linux projects
- **Local Database:** SQLCipher-encrypted SQLite
- **Document Storage:** AES-256 encrypted file storage
- **Authentication:** Local account handling with biometric app lock
- **Notifications:** Local recurring medicine reminders
- **UI:** Material 3, custom mint-green design, responsive cards, and bilingual labels

---

## Project Structure

```text
lib/
├── app.dart              # App configuration
├── main.dart             # Application entry point
├── core/                 # Shared constants, theme, security, and utilities
├── data/                 # Models and local data repositories
├── features/             # Screens and feature implementations
└── state/                # Application state management
```

---

## Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio, VS Code, or another compatible IDE
- A supported device, emulator, or browser

### Run Locally

```bash
flutter pub get
flutter run
```

### Run on Web

```bash
flutter run -d chrome
```

---

## Key Packages

- `sqflite_sqlcipher` – encrypted local database
- `flutter_local_notifications` – medication reminders
- `local_auth` – biometric app lock
- `flutter_secure_storage` – secure local values
- `encrypt` / `crypto` – encrypted document and backup handling
- `image_picker` / `file_picker` – image and document selection
- `google_fonts` – polished typography

---

## Privacy & Security

MediAlert is designed around local-first health data management:

- Sensitive database access can be protected with SQLCipher
- Documents can be encrypted before storage
- Biometric authentication can restrict app access
- Backup and restore operations support encrypted cloud vault use

> Always review app permissions and backup settings before storing real medical or personal data.

---

## About the Developer

**Syed Alauddin Shamim** created MediAlert as a personal health management project focused on usability, security, bilingual access, and Bangladesh-specific health information.

## License

License information has not been added to this repository yet.
