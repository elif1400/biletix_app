# 🎟️ BİLETİXX — Etkinlik Keşfetme & Dijital Bilet Uygulaması

[![Flutter](https://img.shields.io/badge/Flutter-3.50+-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14+-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Firebase](https://img.shields.io/badge/Firebase-Auth%20%26%20Firestore-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com)
[![Gemini AI](https://img.shields.io/badge/Gemini%20AI-Etkinlik%20Asistanı-8E75B2?style=for-the-badge&logo=googlegemini&logoColor=white)](https://aistudio.google.com)
[![iOS Build](https://github.com/elif1400/biletix_app/actions/workflows/ios-build.yml/badge.svg)](https://github.com/elif1400/biletix_app/actions/workflows/ios-build.yml)

**BİLETİXX**, konser, tiyatro ve sahne etkinliklerini keşfetmeyi, interaktif koltuk seçimi yapmayı, dijital QR bilet oluşturmayı ve **Firebase bulut senkronizasyonu** ile **Gemini AI Etkinlik Asistanı** deneyimini tek bir uygulamada birleştiren çok platformlu (Web / iOS / Android) bir Flutter projesidir.

---

## ✨ Öne Çıkan Özellikler

| Modül | Açıklama |
| :--- | :--- |
| 🔐 **Google & E-posta ile Giriş** | Firebase Authentication ile Google (`signInWithPopup`), E-posta/Şifre girişi, kayıt ve şifre sıfırlama. |
| ☁️ **Gerçek Zamanlı Bulut Senkronizasyonu** | Cloud Firestore (`users/{uid}`) üzerinden profil, favoriler, satın alınan biletler ve kayıtlı kartların otomatik kaydedilmesi + tarayıcı yerel önbellek desteği. |
| 🤖 **Gemini AI Etkinlik Asistanı** | Kullanıcının bütçesine, ilgi alanına, favorilerine ve aktif biletlerine göre kişiselleştirilmiş öneriler sunan sohbet asistanı (sohbet içi direkt **Bilet Al** kartları ve API anahtarı olmadan çalışan **Akıllı Yerel Mod**). |
| 🎭 **Etkinlik Keşfet & Filtreleme** | Anlık arama, kategori filtreleri (`Tümü`, `Müzik`, `Tiyatro`, `Sahne`), öne çıkan etkinlik kartı ve favori yönetimi. |
| 💺 **İnteraktif Koltuk Seçimi** | Kavisli sahne görünümü, `VIP / Tribün / Ekonomi` kategori sekmeleri, dolu/boş/seçili koltuk matrisi ve dinamik fiyat hesaplama. |
| 💳 **Sepet, Kupon & Dijital QR Bilet** | Kupon indirimi (`TIYATRO20` / `BISET20`), kayıtlı kart veya canlı önizlemeli yeni kartla ödeme, ödeme sonrası benzersiz kodlu dijital QR bilet oluşturma. |
| 🍏 **Otomatik iOS Build (CI/CD)** | GitHub Actions (`macos-latest`) üzerinde her `main` push'unda otomatik unsigned `.ipa` derlemesi ve Artifact yüklemesi. |

---

## 🛠️ Teknoloji Yığını

- **Framework:** Flutter (`Material 3`), Dart `^3.14.0`
- **Kimlik Doğrulama:** `firebase_auth` (Google Sign-In & Email/Password)
- **Veritabanı & Senkronizasyon:** `cloud_firestore` + `shared_preferences`
- **Yapay Zeka:** Google Gemini API (`gemini-3.1-flash-lite`) — `http` REST entegrasyonu
- **CI/CD:** GitHub Actions (`.github/workflows/ios-build.yml`)

---

## 📁 Proje Mimarisi

```text
biletix_app/
├── .github/workflows/
│   └── ios-build.yml                  # GitHub Actions otomatik iOS (.ipa) derlemesi
├── lib/
│   ├── main.dart                      # Firebase başlatma & oturum yönlendirmesi
│   ├── main_wrapper.dart              # Alt menü (Keşfet, Biletlerim, AI Asistan, Profil)
│   ├── firebase_options.dart          # Firebase Web yapılandırması
│   ├── core/
│   │   ├── models/app_models.dart     # Veri modelleri ve bulut senkronizasyonlu AppState
│   │   ├── services/
│   │   │   ├── firebase_auth_service.dart
│   │   │   ├── firestore_sync_service.dart
│   │   │   └── ai_assistant_service.dart
│   │   ├── theme/app_theme.dart       # Uygulama renk paleti ve tema sistemi
│   │   └── widgets/common_widgets.dart
│   └── features/
│       ├── auth/auth_screens.dart     # Karşılama, Giriş Yap, Kayıt Ol
│       ├── home/home_screen.dart      # Etkinlik Keşfet
│       ├── booking/booking_screens.dart # Koltuk Seçimi, Sepet, Ödeme, Dijital QR Bilet
│       ├── tickets/tickets_screens.dart # Aktif / Geçmiş Biletlerim & QR Detay
│       ├── ai_assistant/ai_assistant_screen.dart # Gemini AI Sohbet Ekranı
│       └── profile/profile_screens.dart # Profil, Senkronizasyon Durumu, Favoriler, Kartlar, Bildirimler
├── FIREBASE_KURULUM.md                # Detaylı Firebase & Gemini API kurulum rehberi
└── pubspec.yaml
```

---

## 🚀 Kurulum ve Çalıştırma

### 1. Projeyi Klonlayın ve Paketleri Yükleyin
```bash
git clone https://github.com/elif1400/biletix_app.git
cd biletix_app
flutter pub get
```

### 2. Web (Chrome) Üzerinde Çalıştırın
```bash
flutter run -d chrome
```

### 3. Canlı Gemini AI Modunu Etkinleştirin (İsteğe Bağlı)
- **Uygulama içinden:** Alt menüden **AI Asistan** sekmesine girin → sağ üstteki **🔑** ikonuna tıklayın → [Google AI Studio](https://aistudio.google.com/apikey) üzerinden aldığınız API anahtarını kaydedin.
- **Komut satırından:**
  ```bash
  flutter run -d chrome --dart-define=GEMINI_API_KEY=ANAHTARINIZ
  ```
> API anahtarı girilmediğinde AI Asistan otomatik olarak **Akıllı Yerel Mod** ile çalışmaya devam eder.

### 4. iOS Derlemesi (.ipa)
Projeyi `main` dalına her gönderdiğinizde [GitHub Actions](https://github.com/elif1400/biletix_app/actions) otomatik olarak `macos-latest` üzerinde iOS derlemesini başlatır ve `biletix_app-ios-unsigned-ipa` çıktısını indirilebilir hale getirir.

> Detaylı Firebase Console ve güvenlik kuralları için [FIREBASE_KURULUM.md](FIREBASE_KURULUM.md) dosyasına göz atabilirsiniz.

---

## 👥 Mobil Ekip (Agile Proje Geliştirme)

- **Osman Uğuz** — Flutter Mimarisi, Firebase (Google Giriş & Firestore Senkronizasyonu), Gemini AI Asistanı
- **Mina Aydın** — UI/UX Tasarım Sistemi, Bileşen Kütüphanesi, Keşfet & Profil Ekranları
- **Arda Berker Özdemir** — Navigasyon, Koltuk Seçimi, Sepet & Dijital QR Bilet Akışı
- **Elif Özbek** — Form Doğrulamaları, UI Testleri & Hata/Geri Bildirim Takibi
