import 'dart:async';
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/firestore_sync_service.dart';

class EventModel {
  final String id;
  final String title;
  final String category;
  final String date;
  final String time;
  final String doorOpen;
  final String ageLimit;
  final String description;
  final String venue;
  final String address;
  final double latitude;
  final double longitude;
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
    required this.doorOpen,
    required this.ageLimit,
    required this.description,
    required this.venue,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.price,
    this.isFeatured = false,
    required this.accentColor,
    required this.icon,
  });
}

class EventReviewModel {
  final String id;
  final String eventId;
  final String authorName;
  final int rating;
  final String comment;
  final String dateLabel;

  const EventReviewModel({
    required this.id,
    required this.eventId,
    required this.authorName,
    required this.rating,
    required this.comment,
    required this.dateLabel,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'eventId': eventId,
        'authorName': authorName,
        'rating': rating,
        'comment': comment,
        'dateLabel': dateLabel,
      };

  factory EventReviewModel.fromMap(Map<String, dynamic> map) {
    return EventReviewModel(
      id: (map['id'] ?? '').toString(),
      eventId: (map['eventId'] ?? '').toString(),
      authorName: (map['authorName'] ?? 'Kullanıcı').toString(),
      rating: (map['rating'] is int)
          ? map['rating'] as int
          : int.tryParse('${map['rating']}') ?? 5,
      comment: (map['comment'] ?? '').toString(),
      dateLabel: (map['dateLabel'] ?? 'Bugün').toString(),
    );
  }
}

class TicketModel {
  final String id;
  final String eventId;
  final String title;
  final String category;
  final String dateTime;
  final String venue;
  final String seatInfo;
  final List<String> seatKeys;
  final String gate;
  final String ticketCode;
  final int price;
  final bool isActive;

  const TicketModel({
    required this.id,
    this.eventId = '',
    required this.title,
    required this.category,
    required this.dateTime,
    required this.venue,
    required this.seatInfo,
    this.seatKeys = const [],
    required this.gate,
    required this.ticketCode,
    required this.price,
    this.isActive = true,
  });

  TicketModel copyWith({bool? isActive}) {
    return TicketModel(
      id: id,
      eventId: eventId,
      title: title,
      category: category,
      dateTime: dateTime,
      venue: venue,
      seatInfo: seatInfo,
      seatKeys: seatKeys,
      gate: gate,
      ticketCode: ticketCode,
      price: price,
      isActive: isActive ?? this.isActive,
    );
  }

  String get qrPayload =>
      'BILETIXX|KOD:$ticketCode|ETKINLIK:$title|TARIH:$dateTime|MEKAN:$venue|KOLTUK:$seatInfo|KAPI:$gate';

  Map<String, dynamic> toMap() => {
        'id': id,
        'eventId': eventId,
        'title': title,
        'category': category,
        'dateTime': dateTime,
        'venue': venue,
        'seatInfo': seatInfo,
        'seatKeys': seatKeys,
        'gate': gate,
        'ticketCode': ticketCode,
        'price': price,
        'isActive': isActive,
      };

  factory TicketModel.fromMap(Map<String, dynamic> map) {
    final rawKeys = map['seatKeys'];
    return TicketModel(
      id: (map['id'] ?? '').toString(),
      eventId: (map['eventId'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      category: (map['category'] ?? 'ETKİNLİK').toString(),
      dateTime: (map['dateTime'] ?? '').toString(),
      venue: (map['venue'] ?? '').toString(),
      seatInfo: (map['seatInfo'] ?? '').toString(),
      seatKeys: rawKeys is List ? rawKeys.map((e) => e.toString()).toList() : const [],
      gate: (map['gate'] ?? 'Kapı A').toString(),
      ticketCode: (map['ticketCode'] ?? '#BLTX-000000').toString(),
      price: (map['price'] is int)
          ? map['price'] as int
          : int.tryParse('${map['price']}') ?? 0,
      isActive: map['isActive'] != false,
    );
  }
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

  Map<String, dynamic> toMap() => {
        'id': id,
        'brand': brand,
        'last4': last4,
        'holder': holder,
        'expiry': expiry,
        'isDefault': isDefault,
      };

  factory SavedCardModel.fromMap(Map<String, dynamic> map) {
    return SavedCardModel(
      id: (map['id'] ?? '').toString(),
      brand: (map['brand'] ?? 'Visa').toString(),
      last4: (map['last4'] ?? '0000').toString(),
      holder: (map['holder'] ?? '').toString(),
      expiry: (map['expiry'] ?? '12/28').toString(),
      isDefault: map['isDefault'] == true,
    );
  }
}

class AppState extends ChangeNotifier {
  static const String _localCacheKey = 'biletixx_user_state_v2';

  String? userId;
  String? userPhotoUrl;
  String userName = 'Ahmet Yılmaz';
  String userEmail = 'ahmet.yilmaz@email.com';
  String userPhone = '+90 532 123 45 67';
  bool pushNotifications = true;
  bool isDarkMode = false;
  String languageCode = 'tr';

  bool isCloudSynced = false;
  bool isSyncing = false;
  DateTime? lastSyncedAt;
  StreamSubscription<Map<String, dynamic>?>? _cloudSub;

  /// Kısa Türkçe / İngilizce metin yardımcısı
  String tr(String turkish, String english) => languageCode == 'en' ? english : turkish;

  final List<EventModel> events = const [
    EventModel(
      id: '1',
      title: 'Duman Konseri',
      category: 'Müzik',
      date: '18 Ekim',
      time: '21:00',
      doorOpen: '19:30',
      ageLimit: '18+',
      description:
          'Türk rock müziğinin efsane grubu Duman, en sevilen klasikleri ve yüksek sahne enerjisiyle Harbiye Cemil Topuzlu Açıkhava Tiyatrosu\'nda müzikseverlerle buluşuyor.',
      venue: 'Harbiye Açıkhava',
      address: 'Harbiye Cemil Topuzlu Açıkhava Tiyatrosu, Şişli / İstanbul',
      latitude: 41.0459,
      longitude: 28.9901,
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
      doorOpen: '19:45',
      ageLimit: '12+',
      description:
          'Wolfgang Amadeus Mozart ile Antonio Salieri\'nin unutulmaz hikayesi; canlı orkestra, görkemli kostümler ve ödüllü kadrosuyla Zorlu PSM sahnesinde.',
      venue: 'Zorlu PSM',
      address: 'Zorlu Performans Sanatları Merkezi, Levazım, Beşiktaş / İstanbul',
      latitude: 41.0668,
      longitude: 29.0176,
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
      doorOpen: '20:00',
      ageLimit: '16+',
      description:
          'Doğu Demirkol, kendi yaşamından ve günlük hayattan absürt gözlemlerle dolu tek kişilik stand-up gösterisiyle BKM sahnesinde izleyiciyle buluşuyor.',
      venue: 'BKM',
      address: 'Beşiktaş Kültür Merkezi, Sinanpaşa, Beşiktaş / İstanbul',
      latitude: 41.0431,
      longitude: 29.0067,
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
      doorOpen: '19:30',
      ageLimit: 'Tüm Yaşlar',
      description:
          'Güçlü vokali ve benzersiz sahne performansıyla Melike Şahin, sevilen şarkılarını Bostancı Gösteri Merkezi\'nde seslendiriyor.',
      venue: 'Bostancı Gösteri Merkezi',
      address: 'Bostancı Gösteri Merkezi, Mehmet Şevki Paşa Cd., Kadıköy / İstanbul',
      latitude: 40.9531,
      longitude: 29.0954,
      price: 450,
      accentColor: Color(0xFF8B5CF6),
      icon: Icons.album_rounded,
    ),
  ];

  /// Etkinlik bazlı yerel + bulut kilitli koltuklar
  final Map<String, Set<String>> occupiedSeatsByEvent = {
    '1': {'A-2', 'A-6', 'B-3', 'B-4', 'C-5', 'D-1', 'D-7'},
    '2': {'A-1', 'A-7', 'B-2', 'C-4', 'C-5', 'E-3'},
    '3': {'A-3', 'B-5', 'C-2', 'D-6'},
    '4': {'A-2', 'B-3', 'B-4', 'D-2', 'E-6'},
  };

  /// Etkinlik yorumları ve puanları
  final List<EventReviewModel> reviews = [
    const EventReviewModel(
      id: 'r1',
      eventId: '1',
      authorName: 'Mina Aydın',
      rating: 5,
      comment: 'Harbiye akustiği ve sahne enerjisi muhteşemdi, kesinlikle tavsiye ederim!',
      dateLabel: '2 gün önce',
    ),
    const EventReviewModel(
      id: 'r2',
      eventId: '2',
      authorName: 'Arda Berker',
      rating: 5,
      comment: 'Zorlu PSM sahne prodüksiyonu ve oyunculuklar kusursuzdu.',
      dateLabel: '1 hafta önce',
    ),
    const EventReviewModel(
      id: 'r3',
      eventId: '3',
      authorName: 'Elif Özbek',
      rating: 4,
      comment: 'Baştan sona çok güldük, BKM ulaşımı da oldukça kolay.',
      dateLabel: '3 gün önce',
    ),
  ];

  final Set<String> favoriteIds = {'1', '4'};

  final List<TicketModel> tickets = [
    const TicketModel(
      id: 't1',
      eventId: '4',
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
      eventId: '1',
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
      eventId: '2',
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
      eventId: '',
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

  Set<String> occupiedSeatsFor(String eventId) {
    return occupiedSeatsByEvent.putIfAbsent(eventId, () => {'A-2', 'B-3', 'C-5'});
  }

  List<EventReviewModel> reviewsFor(String eventId) {
    return reviews.where((r) => r.eventId == eventId).toList();
  }

  double averageRatingFor(String eventId) {
    final list = reviewsFor(eventId);
    if (list.isEmpty) return 4.8;
    final sum = list.fold<int>(0, (acc, r) => acc + r.rating);
    return sum / list.length;
  }

  Map<String, dynamic> _toPersistMap() => {
        'userName': userName,
        'userEmail': userEmail,
        'userPhone': userPhone,
        'userPhotoUrl': userPhotoUrl,
        'pushNotifications': pushNotifications,
        'isDarkMode': isDarkMode,
        'languageCode': languageCode,
        'favoriteIds': favoriteIds.toList(),
        'tickets': tickets.map((t) => t.toMap()).toList(),
        'cards': cards.map((c) => c.toMap()).toList(),
        'reviews': reviews.map((r) => r.toMap()).toList(),
        'occupiedSeatsByEvent': occupiedSeatsByEvent.map((k, v) => MapEntry(k, v.toList())),
      };

  void _applyPersistedMap(Map<String, dynamic> data) {
    if (data['userName'] is String && (data['userName'] as String).isNotEmpty) {
      userName = data['userName'] as String;
    }
    if (data['userEmail'] is String && (data['userEmail'] as String).isNotEmpty) {
      userEmail = data['userEmail'] as String;
    }
    if (data['userPhone'] is String) {
      userPhone = data['userPhone'] as String;
    }
    if (data['userPhotoUrl'] is String) {
      userPhotoUrl = data['userPhotoUrl'] as String;
    }
    if (data['pushNotifications'] is bool) {
      pushNotifications = data['pushNotifications'] as bool;
    }
    if (data['isDarkMode'] is bool) {
      isDarkMode = data['isDarkMode'] as bool;
    }
    if (data['languageCode'] is String && (data['languageCode'] == 'tr' || data['languageCode'] == 'en')) {
      languageCode = data['languageCode'] as String;
    }
    if (data['favoriteIds'] is List) {
      favoriteIds
        ..clear()
        ..addAll((data['favoriteIds'] as List).map((e) => e.toString()));
    }
    if (data['tickets'] is List) {
      final parsed = (data['tickets'] as List)
          .whereType<Map>()
          .map((e) => TicketModel.fromMap(Map<String, dynamic>.from(e)))
          .toList();
      tickets
        ..clear()
        ..addAll(parsed);
    }
    if (data['cards'] is List) {
      final parsed = (data['cards'] as List)
          .whereType<Map>()
          .map((e) => SavedCardModel.fromMap(Map<String, dynamic>.from(e)))
          .toList();
      if (parsed.isNotEmpty) {
        cards
          ..clear()
          ..addAll(parsed);
      }
    }
    if (data['reviews'] is List) {
      final parsed = (data['reviews'] as List)
          .whereType<Map>()
          .map((e) => EventReviewModel.fromMap(Map<String, dynamic>.from(e)))
          .toList();
      if (parsed.isNotEmpty) {
        reviews
          ..clear()
          ..addAll(parsed);
      }
    }
    if (data['occupiedSeatsByEvent'] is Map) {
      final raw = Map<String, dynamic>.from(data['occupiedSeatsByEvent'] as Map);
      for (final entry in raw.entries) {
        if (entry.value is List) {
          occupiedSeatsByEvent[entry.key] = (entry.value as List).map((e) => e.toString()).toSet();
        }
      }
    }
  }

  Future<void> loadLocalCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_localCacheKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        _applyPersistedMap(decoded);
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> _saveLocalCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_localCacheKey, jsonEncode(_toPersistMap()));
    } catch (_) {}
  }

  Future<void> _syncNow() async {
    await _saveLocalCache();
    if (userId == null || !firestoreSyncService.isAvailable) return;

    isSyncing = true;
    notifyListeners();
    try {
      await firestoreSyncService.saveUserData(userId!, _toPersistMap());
      isCloudSynced = true;
      lastSyncedAt = DateTime.now();
    } catch (_) {
      isCloudSynced = false;
    } finally {
      isSyncing = false;
      notifyListeners();
    }
  }

  Future<void> bindToFirebaseUser(
    User user, {
    String? initialName,
    String? initialPhone,
  }) async {
    await _cloudSub?.cancel();
    userId = user.uid;
    userPhotoUrl = user.photoURL;
    if (initialName != null && initialName.trim().isNotEmpty) {
      userName = initialName.trim();
    } else if (user.displayName != null && user.displayName!.trim().isNotEmpty) {
      userName = user.displayName!.trim();
    }
    if (user.email != null && user.email!.trim().isNotEmpty) {
      userEmail = user.email!.trim();
    }
    if (initialPhone != null && initialPhone.trim().isNotEmpty) {
      userPhone = initialPhone.trim();
    }
    notifyListeners();

    if (!firestoreSyncService.isAvailable) {
      await _saveLocalCache();
      return;
    }

    isSyncing = true;
    notifyListeners();
    try {
      final existing = await firestoreSyncService.fetchUserData(user.uid);
      if (existing == null) {
        await firestoreSyncService.saveUserData(user.uid, _toPersistMap());
      } else {
        _applyPersistedMap(existing);
      }
      isCloudSynced = true;
      lastSyncedAt = DateTime.now();
      await _saveLocalCache();

      _cloudSub = firestoreSyncService.watchUserData(user.uid).listen((data) {
        if (data == null) return;
        _applyPersistedMap(data);
        isCloudSynced = true;
        lastSyncedAt = DateTime.now();
        _saveLocalCache();
        notifyListeners();
      });
    } catch (_) {
      isCloudSynced = false;
    } finally {
      isSyncing = false;
      notifyListeners();
    }
  }

  Future<void> applyDemoUser({
    required String name,
    required String email,
    String? phone,
  }) async {
    userId = null;
    isCloudSynced = false;
    if (name.trim().isNotEmpty) userName = name.trim();
    if (email.trim().isNotEmpty) userEmail = email.trim();
    if (phone != null && phone.trim().isNotEmpty) userPhone = phone.trim();
    await _saveLocalCache();
    notifyListeners();
  }

  Future<void> detachFirebaseUser() async {
    await _cloudSub?.cancel();
    _cloudSub = null;
    userId = null;
    userPhotoUrl = null;
    isCloudSynced = false;
    notifyListeners();
  }

  Future<void> forceSync() => _syncNow();

  void toggleFavorite(String eventId) {
    if (favoriteIds.contains(eventId)) {
      favoriteIds.remove(eventId);
    } else {
      favoriteIds.add(eventId);
    }
    notifyListeners();
    unawaited(_syncNow());
  }

  void markAllNotificationsRead() {
    for (final n in notifications) {
      n.isUnread = false;
    }
    notifyListeners();
  }

  void setPushNotifications(bool value) {
    pushNotifications = value;
    notifyListeners();
    unawaited(_syncNow());
  }

  void setDarkMode(bool value) {
    isDarkMode = value;
    notifyListeners();
    unawaited(_syncNow());
  }

  void setLanguage(String code) {
    languageCode = code;
    notifyListeners();
    unawaited(_syncNow());
  }

  void updateProfile(String name, String email, String phone) {
    userName = name.trim();
    userEmail = email.trim();
    userPhone = phone.trim();
    notifyListeners();
    unawaited(_syncNow());
  }

  void addReview({
    required String eventId,
    required int rating,
    required String comment,
  }) {
    reviews.insert(
      0,
      EventReviewModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        eventId: eventId,
        authorName: userName,
        rating: rating,
        comment: comment.trim(),
        dateLabel: tr('Az önce', 'Just now'),
      ),
    );
    notifyListeners();
    unawaited(_syncNow());
  }

  void addTicket(TicketModel ticket) {
    tickets.insert(0, ticket);
    if (ticket.eventId.isNotEmpty && ticket.seatKeys.isNotEmpty) {
      occupiedSeatsFor(ticket.eventId).addAll(ticket.seatKeys);
      unawaited(firestoreSyncService.reserveSeats(ticket.eventId, ticket.seatKeys));
    }
    notifications.insert(
      0,
      NotificationModel(
        title: tr('Yeni Bilet Kaydedildi! 🎟️', 'New Ticket Saved! 🎟️'),
        body: '${ticket.title} biletiniz bulut hesabınıza senkronize edildi.',
        time: tr('Az önce', 'Just now'),
        icon: Icons.confirmation_number_rounded,
        iconColor: const Color(0xFF4E46E5),
        isUnread: true,
      ),
    );
    notifyListeners();
    unawaited(_syncNow());
  }

  void cancelTicket(String ticketId) {
    final idx = tickets.indexWhere((t) => t.id == ticketId);
    if (idx == -1) return;
    final ticket = tickets[idx];
    tickets[idx] = ticket.copyWith(isActive: false);

    if (ticket.eventId.isNotEmpty && ticket.seatKeys.isNotEmpty) {
      occupiedSeatsFor(ticket.eventId).removeAll(ticket.seatKeys);
      unawaited(firestoreSyncService.releaseSeats(ticket.eventId, ticket.seatKeys));
    }

    notifications.insert(
      0,
      NotificationModel(
        title: tr('Bilet İade Edildi', 'Ticket Refunded'),
        body: '${ticket.title} (${ticket.ticketCode}) iptal edildi. ₺${ticket.price} iade sürecine alındı.',
        time: tr('Az önce', 'Just now'),
        icon: Icons.check_circle_rounded,
        iconColor: const Color(0xFF10B981),
        isUnread: true,
      ),
    );
    notifyListeners();
    unawaited(_syncNow());
  }

  void addCard(SavedCardModel card) {
    cards.add(card);
    notifyListeners();
    unawaited(_syncNow());
  }
}

final AppState appState = AppState();
