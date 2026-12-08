import 'package:flutter/material.dart';

class EventModel {
  final String id;
  final String title;
  final String category;
  final String date;
  final String time;
  final String venue;
  final int price;
  final bool isFeatured;
  final Color accentColor;
  final IconData icon;

  const EventModel({
    required this.id,
    required this.title,
    required this.category,
    required this.date,
    required this.time,
    required this.venue,
    required this.price,
    this.isFeatured = false,
    required this.accentColor,
    required this.icon,
  });
}

class TicketModel {
  final String id;
  final String title;
  final String category;
  final String dateTime;
  final String venue;
  final String seatInfo;
  final String gate;
  final String ticketCode;
  final int price;
  final bool isActive;

  const TicketModel({
    required this.id,
    required this.title,
    required this.category,
    required this.dateTime,
    required this.venue,
    required this.seatInfo,
    required this.gate,
    required this.ticketCode,
    required this.price,
    this.isActive = true,
  });
}

class NotificationModel {
  final String title;
  final String body;
  final String time;
  final IconData icon;
  final Color iconColor;
  bool isUnread;

  NotificationModel({
    required this.title,
    required this.body,
    required this.time,
    required this.icon,
    required this.iconColor,
    this.isUnread = true,
  });
}

class SavedCardModel {
  final String id;
  final String brand;
  final String last4;
  final String holder;
  final String expiry;
  final bool isDefault;

  const SavedCardModel({
    required this.id,
    required this.brand,
    required this.last4,
    required this.holder,
    required this.expiry,
    this.isDefault = false,
  });
}

class AppState extends ChangeNotifier {
  String userName = 'Ahmet Yılmaz';
  String userEmail = 'ahmet.yilmaz@email.com';
  String userPhone = '+90 532 123 45 67';
  bool pushNotifications = true;

  final List<EventModel> events = const [
    EventModel(
      id: '1',
      title: 'Duman Konseri',
      category: 'Müzik',
      date: '18 Ekim',
      time: '21:00',
      venue: 'Harbiye Açıkhava',
      price: 450,
      isFeatured: true,
      accentColor: Color(0xFF4E46E5),
      icon: Icons.music_note_rounded,
    ),
    EventModel(
      id: '2',
      title: 'Amadeus',
      category: 'Tiyatro',
      date: '24 Ekim',
      time: '20:30',
      venue: 'Zorlu PSM',
      price: 600,
      accentColor: Color(0xFFEC4899),
      icon: Icons.theater_comedy_rounded,
    ),
    EventModel(
      id: '3',
      title: 'Doğu Demirkol',
      category: 'Sahne',
      date: '29 Ekim',
      time: '21:00',
      venue: 'BKM',
      price: 350,
      accentColor: Color(0xFFF59E0B),
      icon: Icons.mic_external_on_rounded,
    ),
    EventModel(
      id: '4',
      title: 'Melike Şahin Konseri',
      category: 'Müzik',
      date: '15 Kasım',
      time: '21:00',
      venue: 'Bostancı Gösteri Merkezi',
      price: 450,
      accentColor: Color(0xFF8B5CF6),
      icon: Icons.album_rounded,
    ),
  ];

  final Set<String> favoriteIds = {'1', '4'};

  final List<TicketModel> tickets = [
    const TicketModel(
      id: 't1',
      title: 'Melike Şahin Konseri',
      category: 'KONSER',
      dateTime: '15 Kasım 2026, 21:00',
      venue: 'Bostancı Gösteri Merkezi',
      seatInfo: 'Blok A • Sıra 4 • Koltuk 12-13',
      gate: 'Kapı B',
      ticketCode: '#BLTX-884920',
      price: 450,
      isActive: true,
    ),
    const TicketModel(
      id: 't2',
      title: 'Rock Festivali 2026',
      category: 'FESTİVAL',
      dateTime: '22 Kasım 2026, 18:00',
      venue: 'KüçükÇiftlik Park',
      seatInfo: 'Genel Giriş • Sahne Önü',
      gate: 'Kapı A',
      ticketCode: '#BLTX-773104',
      price: 850,
      isActive: true,
    ),
    const TicketModel(
      id: 't3',
      title: 'Amadeus Tiyatro',
      category: 'TİYATRO',
      dateTime: '05 Aralık 2026, 20:30',
      venue: 'Zorlu PSM',
      seatInfo: 'Balkon 1 • Sıra 2 • Koltuk 8',
      gate: 'Ana Giriş',
      ticketCode: '#BLTX-662019',
      price: 600,
      isActive: true,
    ),
    const TicketModel(
      id: 't4',
      title: 'Anadolu Efes - Fenerbahçe',
      category: 'SPOR',
      dateTime: '12 Eylül 2026, 20:00',
      venue: 'Sinan Erdem Spor Salonu',
      seatInfo: 'Tribün 104 • Sıra 7 • Koltuk 14',
      gate: 'Kapı C',
      ticketCode: '#BLTX-441092',
      price: 500,
      isActive: false,
    ),
  ];

  final List<NotificationModel> notifications = [
    NotificationModel(
      title: 'Biletiniz Hazır! 🎉',
      body: 'Duman Konseri dijital biletiniz oluşturuldu ve cüzdanınıza eklendi.',
      time: '5 dk önce',
      icon: Icons.confirmation_number_rounded,
      iconColor: const Color(0xFF4E46E5),
      isUnread: true,
    ),
    NotificationModel(
      title: '%20 İndirim Kuponu!',
      body: 'Hafta sonu tiyatro etkinliklerinde geçerli TIYATRO20 kodunu kullanın.',
      time: '2 saat önce',
      icon: Icons.local_offer_rounded,
      iconColor: const Color(0xFFF59E0B),
      isUnread: true,
    ),
    NotificationModel(
      title: 'Bilet İade Başarılı',
      body: 'İptal ettiğiniz etkinlik tutarı kayıtlı kartınıza aktarıldı.',
      time: '1 gün önce',
      icon: Icons.check_circle_rounded,
      iconColor: const Color(0xFF10B981),
      isUnread: false,
    ),
    NotificationModel(
      title: 'Yeni Etkinlik Alarmı',
      body: 'Takip ettiğiniz Duman grubu İstanbul için yeni konser tarihi ekledi.',
      time: '3 gün önce',
      icon: Icons.notifications_active_rounded,
      iconColor: const Color(0xFFEC4899),
      isUnread: false,
    ),
  ];

  final List<SavedCardModel> cards = [
    const SavedCardModel(
      id: 'c1',
      brand: 'Mastercard',
      last4: '4582',
      holder: 'AHMET YILMAZ',
      expiry: '12/28',
      isDefault: true,
    ),
    const SavedCardModel(
      id: 'c2',
      brand: 'Visa',
      last4: '8910',
      holder: 'AHMET YILMAZ',
      expiry: '09/27',
      isDefault: false,
    ),
  ];

  void toggleFavorite(String eventId) {
    if (favoriteIds.contains(eventId)) {
      favoriteIds.remove(eventId);
    } else {
      favoriteIds.add(eventId);
    }
    notifyListeners();
  }

  void markAllNotificationsRead() {
    for (final n in notifications) {
      n.isUnread = false;
    }
    notifyListeners();
  }

  void updateProfile(String name, String email, String phone) {
    userName = name;
    userEmail = email;
    userPhone = phone;
    notifyListeners();
  }

  void addTicket(TicketModel ticket) {
    tickets.insert(0, ticket);
    notifyListeners();
  }

  void addCard(SavedCardModel card) {
    cards.add(card);
    notifyListeners();
  }
}

final AppState appState = AppState();