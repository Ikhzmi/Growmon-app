# 👶 Growmon - Aplikasi Pemantauan Tumbuh Kembang Anak

> Sistem pemantauan tumbuh kembang anak berbasis standar WHO dengan fitur KPSP dan rekomendasi gizi.

[![Flutter](https://img.shields.io/badge/Flutter-3.27.2-blue.svg)](https://flutter.dev/)
[![Firebase](https://img.shields.io/badge/Firebase-Latest-orange.svg)](https://firebase.google.com/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

---

## 📋 Tentang Aplikasi

Growmon adalah aplikasi mobile untuk membantu orang tua memantau pertumbuhan dan perkembangan anak usia 6-24 bulan berdasarkan:

- **Standar Antropometri WHO** - Z-Score untuk BB/U, TB/U, BB/TB
- **KPSP (Kuesioner Pra Skrining Perkembangan)** - Evaluasi perkembangan anak
- **Rekomendasi Gizi & Stimulasi** - Sesuai status gizi dan perkembangan
- **Offline Mode** - Tetap berfungsi tanpa koneksi internet
- **Dashboard Admin** - Monitoring data anak untuk tenaga kesehatan

---

## 🚀 Quick Start

### Prerequisites

- Flutter SDK 3.27.2 atau lebih baru
- Dart SDK 3.7.2 atau lebih baru
- Android Studio / VS Code
- Firebase account

### Installation

```bash
# Clone repository
git clone https://github.com/your-org/growmon_app.git
cd growmon_app

# Install dependencies
flutter pub get

# Run app
flutter run
```

---

## 🧪 Testing

### Integration Tests

```bash
# Run all integration tests
flutter test integration_test

# Run specific test
flutter test integration_test/auth_flow_test.dart
flutter test integration_test/offline_sync_test.dart

# With verbose output
flutter test integration_test --verbose
```

**Quick Start:** See [integration_test/QUICK_START.md](integration_test/QUICK_START.md)

**Full Guide:** See [integration_test/README.md](integration_test/README.md)

### Unit Tests

```bash
# Run all unit tests
flutter test

# With coverage
flutter test --coverage
```

---

## 📁 Project Structure

```
lib/
├── core/               # Core utilities, theme, Firebase
├── features/           # Feature modules (auth, growth, kpsp, etc.)
└── shared/            # Shared widgets & models

integration_test/       # Integration tests
├── auth_flow_test.dart
├── offline_sync_test.dart
├── helpers/           # Test utilities
└── fixtures/          # Mock data

test/                  # Unit tests
└── core/
```

---

## 🎯 Features

### ✅ Completed (Sprint 1-5)

- ✅ Firebase Authentication (Email/Password)
- ✅ Firestore Database
- ✅ Z-Score Calculator (WHO Standards)
- ✅ KPSP Engine
- ✅ Recommendation Engine
- ✅ Offline Mode & Sync
- ✅ Push Notifications
- ✅ Admin Dashboard

### 🚧 In Progress (Sprint 6)

- 🚧 Integration Tests
- 🚧 Unit Tests
- 🚧 Performance Optimization
- 🚧 Production Deployment

---

## 👥 Team

**Dev A - Backend & Infrastructure:**
- Firebase setup & configuration
- Auth, Firestore, FCM
- Z-Score, KPSP, Recommendation engines
- Offline sync & caching
- Testing & deployment

**Dev B - UI/UX:**
- Design system
- All screens & components
- User flows
- Animations & interactions

---

## 📚 Documentation

- [Design Document](design.md) - Design system & architecture
- [Dev A Plan](plan_devA.md) - Backend development plan
- [Dev B Plan](plan_devB.md) - Frontend development plan
- [Sprint 6 Testing](SPRINT_6_TESTING.md) - Testing documentation
- [Sprint 6 Summary](SPRINT_6_SUMMARY.md) - Sprint 6 progress

---

## 🔧 Development

### Run in Development Mode

```bash
flutter run --debug
```

### Build for Production

```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS
flutter build ios --release
```

### Code Analysis

```bash
# Analyze code
flutter analyze

# Format code
flutter format .
```

---

## 🐛 Troubleshooting

### Common Issues

**Firebase Connection Error:**
- Check `google-services.json` (Android)
- Check `GoogleService-Info.plist` (iOS)
- Verify internet connection

**Build Error:**
```bash
flutter clean
flutter pub get
flutter run
```

**Test Timeout:**
```bash
flutter test --timeout=5m
```

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 🙏 Acknowledgments

- **WHO** - Standar Antropometri Anak
- **Kemenkes RI** - Panduan KPSP
- **Tim Peneliti:**
  - Sukaisi, S.SiT, M.Biomed (Ketua)
  - Zuraidah, S.SiT, M.Kes
  - Alfrianne, SST, MKM

---

## 📞 Contact

**Issues & Bugs:** [GitHub Issues](https://github.com/your-org/growmon_app/issues)

**Email:** support@growmon.app

---

**Made with ❤️ for Indonesian children**
