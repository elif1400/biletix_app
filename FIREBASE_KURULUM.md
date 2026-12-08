# BİLETİXX — Firebase, Google Giriş & Gemini AI Kurulum Rehberi

Uygulama şu an **yerel modda** (tarayıcı belleğine kaydederek ve akıllı yerel AI moduyla) hemen çalışır. Gerçek **Google ile Giriş**, **Cloud Firestore Bulut Senkronizasyonu** ve **Canlı Gemini AI** özelliklerini açmak için aşağıdaki adımları izleyin.

---

## 1. Firebase Projesi Oluşturma (Web / Chrome)

1. [Firebase Console](https://console.firebase.google.com/) adresine gidin ve **Add project (Proje ekle)** butonuna tıklayın (ör. `biletixx-app`).
2. Proje açılınca sol menüden **Authentication → Sign-in method** bölümüne girin:
   - **Google** seçeneğini **Etkinleştir (Enable)** yapın ve destek e-postası seçip kaydedin.
   - **E-posta/Şifre (Email/Password)** seçeneğini de etkinleştirin.
3. Sol menüden **Firestore Database → Veritabanı oluştur (Create database)** deyin:
   - Test modunda başlatabilir veya **Kurallar (Rules)** sekmesine şu güvenli kuralı yapıştırabilirsiniz:
   ```javascript
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /users/{userId} {
         allow read, write: if request.auth != null && request.auth.uid == userId;
       }
     }
   }
   ```
4. **Proje Ayarları (Dişli ikonu) → Uygulamalarınız → Web (`</>`)** ekleyin.
5. Size verilen `firebaseConfig` bilgilerini `lib/firebase_options.dart` dosyasındaki `web` alanına yapıştırın:
   ```dart
   static const FirebaseOptions web = FirebaseOptions(
     apiKey: 'AIzaSy...',
     appId: '1:123456:web:abcdef',
     messagingSenderId: '123456',
     projectId: 'biletixx-app',
     authDomain: 'biletixx-app.firebaseapp.com',
     storageBucket: 'biletixx-app.firebasestorage.app',
   );
   ```

> **Not:** Uygulamayı `localhost` üzerinde çalıştırdığınızda Firebase Authentication `localhost` domainine varsayılan olarak izin verir.

---

## 2. Gemini AI Asistanı Etkinleştirme

1. [Google AI Studio](https://aistudio.google.com/apikey) adresinden ücretsiz bir **Gemini API Key** oluşturun.
2. İki yöntemden biriyle anahtarı ekleyin:
   - **Uygulama içinden (En kolay):** Alt menüden **AI Asistan** sekmesine girin → sağ üstteki **🔑 (Anahtar)** ikonuna tıklayın → API anahtarınızı yapıştırıp **Kaydet** deyin.
   - **Terminalden çalıştırırken:**
     ```bash
     flutter run -d chrome --dart-define=GEMINI_API_KEY=AIzaSy_ANAHTARINIZ
     ```

API anahtarı girilmediğinde AI Asistan otomatik olarak **Akıllı Yerel Mod** ile bütçe, kategori, bilet ve kupon sorularına yanıt vermeye devam eder.

---

## 3. Chrome'da Çalıştırma

```bash
flutter run -d chrome
```
