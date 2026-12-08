import 'package:flutter/material.dart';
import '../../core/models/app_models.dart';
import '../../core/services/firebase_auth_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../auth/auth_screens.dart';
import '../events/event_detail_screen.dart';

// EKRAN 7: Profil & Ayarlar
class ProfileSettingsScreen extends StatelessWidget {
  const ProfileSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(appState.tr('Profil & Ayarlar', 'Profile & Settings')),
            automaticallyImplyLeading: false,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Kullanıcı Kartı
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.primaryLight,
                        backgroundImage: appState.userPhotoUrl != null && appState.userPhotoUrl!.isNotEmpty
                            ? NetworkImage(appState.userPhotoUrl!)
                            : null,
                        child: appState.userPhotoUrl == null || appState.userPhotoUrl!.isEmpty
                            ? const Icon(Icons.person_rounded, color: AppColors.primary, size: 30)
                            : null,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(appState.userName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                            const SizedBox(height: 2),
                            Text(appState.userEmail, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                // Firebase Bulut Senkronizasyon Kartı
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: appState.isCloudSynced ? AppColors.successLight : AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        appState.isSyncing
                            ? Icons.sync_rounded
                            : appState.isCloudSynced
                                ? Icons.cloud_done_rounded
                                : Icons.cloud_off_rounded,
                        color: appState.isCloudSynced ? AppColors.success : AppColors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              appState.isSyncing
                                  ? 'Buluta senkronize ediliyor...'
                                  : appState.isCloudSynced
                                      ? 'Firebase ile Senkronize'
                                      : 'Yerel Kayıt Aktif',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: appState.isCloudSynced ? AppColors.success : AppColors.primary,
                              ),
                            ),
                            Text(
                              appState.isCloudSynced
                                  ? 'Biletleriniz ve favorileriniz otomatik kaydedilir.'
                                  : 'firebase_options.dart eklendiğinde bulut senkronizasyonu açılır.',
                              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Şimdi Senkronize Et',
                        icon: Icon(
                          Icons.refresh_rounded,
                          color: appState.isCloudSynced ? AppColors.success : AppColors.primary,
                          size: 20,
                        ),
                        onPressed: () async {
                          await appState.forceSync();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  appState.isCloudSynced
                                      ? 'Veriler Firebase ile senkronize edildi.'
                                      : 'Veriler yerel tarayıcı belleğine kaydedildi.',
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'HESAP VE ÖDEMELER',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 10),
                _SettingsTile(
                  icon: Icons.favorite_border_rounded,
                  title: 'Favori Etkinliklerim',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FavoritesScreen())),
                ),
                const SizedBox(height: 10),
                _SettingsTile(
                  icon: Icons.credit_card_rounded,
                  title: 'Ödeme Yöntemlerim',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PaymentMethodsScreen())),
                ),
                const SizedBox(height: 22),
                const Text(
                  'TERCİHLER',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceOf(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.borderOf(context)),
                  ),
                  child: Column(
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        activeThumbColor: AppColors.primary,
                        secondary: const Icon(Icons.notifications_none_rounded, color: AppColors.primary),
                        title: Text(
                          appState.tr('Anlık Bildirimler', 'Push Notifications'),
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                        ),
                        value: appState.pushNotifications,
                        onChanged: (val) => appState.setPushNotifications(val),
                      ),
                      Divider(height: 1, color: AppColors.borderOf(context)),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        activeThumbColor: AppColors.primary,
                        secondary: const Icon(Icons.dark_mode_outlined, color: AppColors.primary),
                        title: Text(
                          appState.tr('Karanlık Mod', 'Dark Mode'),
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                        ),
                        value: appState.isDarkMode,
                        onChanged: (val) => appState.setDarkMode(val),
                      ),
                      Divider(height: 1, color: AppColors.borderOf(context)),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.language_rounded, color: AppColors.primary),
                        title: Text(
                          appState.tr('Uygulama Dili', 'App Language'),
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                        ),
                        trailing: SegmentedButton<String>(
                          segments: const [
                            ButtonSegment(value: 'tr', label: Text('TR', style: TextStyle(fontSize: 12))),
                            ButtonSegment(value: 'en', label: Text('EN', style: TextStyle(fontSize: 12))),
                          ],
                          selected: {appState.languageCode},
                          onSelectionChanged: (set) => appState.setLanguage(set.first),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                SecondaryButton(
                  label: 'Çıkış Yap',
                  icon: Icons.logout_rounded,
                  bgColor: AppColors.errorLight,
                  textColor: AppColors.error,
                  onPressed: () async {
                    await authService.signOut();
                    await appState.detachFirebaseUser();
                    if (!context.mounted) return;
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                      (_) => false,
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _SettingsTile({required this.icon, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 22),
            const SizedBox(width: 14),
            Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14))),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

// EKRAN 8: Ödeme Yöntemlerim
class PaymentMethodsScreen extends StatelessWidget {
  const PaymentMethodsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final primaryCard = appState.cards.first;

        return Scaffold(
          appBar: AppBar(title: const Text('Ödeme Yöntemlerim')),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'KAYITLI KARTLARIM',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  height: 165,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, Color(0xFF3730A3)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Icon(Icons.credit_card_rounded, color: Colors.white, size: 28),
                      Text(
                        '•••• •••• •••• ${primaryCard.last4}',
                        style: const TextStyle(color: Colors.white, fontSize: 18, letterSpacing: 1.5, fontWeight: FontWeight.w700),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(primaryCard.holder, style: const TextStyle(color: Colors.white, fontSize: 12)),
                          Text(primaryCard.expiry, style: const TextStyle(color: Colors.white, fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ...appState.cards.map(
                  (card) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.credit_card, color: AppColors.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('•••• •••• •••• ${card.last4}', style: const TextStyle(fontWeight: FontWeight.w700)),
                              if (card.isDefault)
                                const Text('Varsayılan Kart', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                        const Icon(Icons.more_horiz, color: AppColors.textSecondary),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'DİĞER YÖNTEMLER',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.apple_rounded, size: 24),
                      const SizedBox(width: 10),
                      const Expanded(child: Text('Apple Pay', style: TextStyle(fontWeight: FontWeight.w700))),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: AppColors.successLight, borderRadius: BorderRadius.circular(6)),
                        child: const Text('Bağlı', style: TextStyle(color: AppColors.success, fontSize: 11, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SecondaryButton(
                  label: '+ Yeni Kart Ekle',
                  onPressed: () {
                    appState.addCard(
                      const SavedCardModel(
                        id: 'c3',
                        brand: 'Mastercard',
                        last4: '3319',
                        holder: 'AHMET YILMAZ',
                        expiry: '06/29',
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// EKRAN 9: Profili Düzenle
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: appState.userName);
    _emailCtrl = TextEditingController(text: appState.userEmail);
    _phoneCtrl = TextEditingController(text: appState.userPhone);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profili Düzenle')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 42,
              backgroundColor: AppColors.primaryLight,
              child: Icon(Icons.person_rounded, size: 44, color: AppColors.primary),
            ),
            const SizedBox(height: 8),
            const Text('Fotoğrafı Değiştir', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(height: 22),
            TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Ad Soyad')),
            const SizedBox(height: 14),
            TextField(controller: _emailCtrl, decoration: const InputDecoration(labelText: 'E-posta Adresi')),
            const SizedBox(height: 14),
            TextField(controller: _phoneCtrl, decoration: const InputDecoration(labelText: 'Telefon Numarası')),
            const SizedBox(height: 28),
            PrimaryButton(
              label: 'Kaydet',
              onPressed: () {
                appState.updateProfile(_nameCtrl.text, _emailCtrl.text, _phoneCtrl.text);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}

// EKRAN 10: Favori Etkinlikler
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final favEvents = appState.events.where((e) => appState.favoriteIds.contains(e.id)).toList();

        return Scaffold(
          appBar: AppBar(title: const Text('Favori Etkinlikler')),
          body: favEvents.isEmpty
              ? const Center(child: Text('Henüz favori etkinliğiniz yok.', style: TextStyle(color: AppColors.textSecondary)))
              : ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: favEvents.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final event = favEvents[index];
                    return InkWell(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => EventDetailScreen(event: event)),
                      ),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: event.accentColor.withAlpha(30),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(event.icon, color: event.accentColor),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(event.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                                  const SizedBox(height: 4),
                                  Text('${event.date} • ${event.venue}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.favorite_rounded, color: AppColors.error),
                              onPressed: () => appState.toggleFavorite(event.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}

// EKRAN 11: Bildirimler
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Bildirimler'),
            actions: [
              IconButton(
                icon: const Icon(Icons.done_all_rounded, color: AppColors.primary),
                onPressed: appState.markAllNotificationsRead,
              ),
            ],
          ),
          body: ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: appState.notifications.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = appState.notifications[index];
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: item.isUnread ? AppColors.primaryLight : AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: item.iconColor.withAlpha(30),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(item.icon, color: item.iconColor, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(item.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                              Text(item.time, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(item.body, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}