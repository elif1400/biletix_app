import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_models.dart';

class AiChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final List<EventModel> suggestedEvents;
  final bool fromGemini;

  AiChatMessage({
    required this.text,
    required this.isUser,
    DateTime? timestamp,
    this.suggestedEvents = const [],
    this.fromGemini = false,
  }) : timestamp = timestamp ?? DateTime.now();
}

class AiAssistantService {
  static const String _apiKeyPref = 'biletixx_gemini_api_key';
  static const String _envApiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const String _modelName = 'gemini-3.1-flash-lite';

  String? _cachedApiKey;

  Future<String> getApiKey() async {
    if (_cachedApiKey != null && _cachedApiKey!.isNotEmpty) {
      return _cachedApiKey!;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_apiKeyPref)?.trim() ?? '';
      if (saved.isNotEmpty) {
        _cachedApiKey = saved;
        return saved;
      }
    } catch (_) {}
    return _envApiKey.trim();
  }

  Future<void> saveApiKey(String key) async {
    final trimmed = key.trim();
    _cachedApiKey = trimmed;
    final prefs = await SharedPreferences.getInstance();
    if (trimmed.isEmpty) {
      await prefs.remove(_apiKeyPref);
    } else {
      await prefs.setString(_apiKeyPref, trimmed);
    }
  }

  Future<bool> hasApiKey() async => (await getApiKey()).isNotEmpty;

  String _buildSystemPrompt() {
    final eventsSummary = appState.events
        .map((e) => '- [id:${e.id}] ${e.title} | Kategori: ${e.category} | Tarih: ${e.date} ${e.time} | Mekan: ${e.venue} | Fiyat: ₺${e.price}')
        .join('\n');

    final activeTickets = appState.tickets.where((t) => t.isActive).toList();
    final ticketsSummary = activeTickets.isEmpty
        ? 'Aktif bilet yok.'
        : activeTickets
            .map((t) => '- ${t.title} (${t.dateTime}, ${t.venue}, ${t.seatInfo}, Kod: ${t.ticketCode})')
            .join('\n');

    final favTitles = appState.events
        .where((e) => appState.favoriteIds.contains(e.id))
        .map((e) => e.title)
        .join(', ');

    return '''
Sen BİLETİXX uygulamasının yapay zeka etkinlik ve bilet asistanısın.
Kullanıcı adı: ${appState.userName}
Favori etkinlikler: ${favTitles.isEmpty ? 'Yok' : favTitles}

Mevcut Etkinlik Kataloğu:
$eventsSummary

Kullanıcının Aktif Biletleri:
$ticketsSummary

Kurallar:
- Her zaman samimi, kısa ve net Türkçe cevap ver.
- Etkinlik önerirken yukarıdaki katalogdaki gerçek isimleri, tarihleri, mekanları ve fiyatları kullan.
- Sepet ekranında herhangi bir indirim kodu (ör. TIYATRO20 veya BISET20) girildiğinde ₺50 indirim uygulandığını bil.
- Cevaplarını gereksiz uzatma, madde işaretleri kullan.
''';
  }

  List<EventModel> _matchRelevantEvents(String query, String replyText) {
    final combined = '${query.toLowerCase()} ${replyText.toLowerCase()}';
    final matched = <EventModel>[];

    for (final event in appState.events) {
      final titleHit = combined.contains(event.title.toLowerCase()) ||
          combined.contains(event.title.toLowerCase().split(' ').first);
      final venueHit = combined.contains(event.venue.toLowerCase().split(' ').first);
      final catHit = (combined.contains('konser') || combined.contains('müzik')) &&
              event.category == 'Müzik' ||
          combined.contains('tiyatro') && event.category == 'Tiyatro' ||
          (combined.contains('sahne') || combined.contains('komedi') || combined.contains('stand')) &&
              event.category == 'Sahne';

      if (titleHit || venueHit || catHit) {
        matched.add(event);
      }
    }

    // Bütçe sorgusuysa fiyat filtresi uygula
    final budgetMatch = RegExp(r'(\d{3,4})\s*(tl|₺)?\s*(altı|altinda|altında|kadar|bütçe)').firstMatch(query.toLowerCase());
    if (budgetMatch != null) {
      final limit = int.tryParse(budgetMatch.group(1) ?? '');
      if (limit != null) {
        return appState.events.where((e) => e.price <= limit).toList();
      }
    }

    return matched.take(3).toList();
  }

  Future<AiChatMessage> sendMessage({
    required String userText,
    required List<AiChatMessage> history,
  }) async {
    final apiKey = await getApiKey();

    if (apiKey.isNotEmpty) {
      try {
        final reply = await _callGeminiApi(
          apiKey: apiKey,
          userText: userText,
          history: history,
        );
        return AiChatMessage(
          text: reply,
          isUser: false,
          fromGemini: true,
          suggestedEvents: _matchRelevantEvents(userText, reply),
        );
      } catch (e) {
        final fallback = _buildLocalSmartReply(userText);
        return AiChatMessage(
          text: '${fallback.text}\n\n(Not: Gemini API bağlantısı kurulamadı, akıllı yerel mod yanıt verdi.)',
          isUser: false,
          fromGemini: false,
          suggestedEvents: fallback.suggestedEvents,
        );
      }
    }

    return _buildLocalSmartReply(userText);
  }

  Future<String> _callGeminiApi({
    required String apiKey,
    required String userText,
    required List<AiChatMessage> history,
  }) async {
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$_modelName:generateContent',
    );

    final recentHistory = history.length > 8 ? history.sublist(history.length - 8) : history;
    final contents = <Map<String, dynamic>>[
      for (final msg in recentHistory)
        {
          'role': msg.isUser ? 'user' : 'model',
          'parts': [
            {'text': msg.text},
          ],
        },
      {
        'role': 'user',
        'parts': [
          {'text': userText},
        ],
      },
    ];

    final response = await http
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': apiKey,
          },
          body: jsonEncode({
            'systemInstruction': {
              'parts': [
                {'text': _buildSystemPrompt()},
              ],
            },
            'contents': contents,
            'generationConfig': {
              'temperature': 0.7,
              'maxOutputTokens': 500,
            },
          }),
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}: ${response.body}');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = decoded['candidates'] as List?;
    if (candidates == null || candidates.isEmpty) {
      throw Exception('Boş yanıt');
    }

    final parts = (candidates.first['content']?['parts'] as List?) ?? [];
    final text = parts.map((p) => p['text']?.toString() ?? '').join().trim();
    if (text.isEmpty) throw Exception('Boş metin');
    return text;
  }

  AiChatMessage _buildLocalSmartReply(String query) {
    final q = query.toLowerCase();

    // 1) Biletlerim sorgusu
    if (q.contains('biletlerim') || q.contains('aktif bilet') || q.contains('qr')) {
      final active = appState.tickets.where((t) => t.isActive).toList();
      if (active.isEmpty) {
        return AiChatMessage(
          text: 'Şu anda aktif biletiniz görünmüyor. Keşfet sekmesinden veya buradan yeni etkinlik seçebilirsiniz!',
          isUser: false,
          suggestedEvents: appState.events.take(2).toList(),
        );
      }
      final lines = active
          .map((t) => '• ${t.title} — ${t.dateTime} (${t.venue}, ${t.gate}, Kod: ${t.ticketCode})')
          .join('\n');
      return AiChatMessage(
        text: 'Toplam ${active.length} aktif biletiniz var:\n\n$lines\n\nBiletlerim sekmesinden QR kodunuzu gösterebilirsiniz.',
        isUser: false,
      );
    }

    // 2) İndirim / Kupon
    if (q.contains('indirim') || q.contains('kupon') || q.contains('kampanya')) {
      return AiChatMessage(
        text: 'Sepet ekranında **TIYATRO20** veya **BISET20** kodunu kullanarak bilet tutarınızdan anında **₺50 indirim** kazanabilirsiniz!',
        isUser: false,
        suggestedEvents: [appState.events[1]],
      );
    }

    // 3) Favoriler
    if (q.contains('favori') || q.contains('beğen')) {
      final favs = appState.events.where((e) => appState.favoriteIds.contains(e.id)).toList();
      if (favs.isEmpty) {
        return AiChatMessage(
          text: 'Henüz favori etkinliğiniz yok. Öne çıkan etkinliklere göz atmak ister misiniz?',
          isUser: false,
          suggestedEvents: appState.events.take(2).toList(),
        );
      }
      final list = favs.map((e) => '• ${e.title} (${e.date} • ₺${e.price})').join('\n');
      return AiChatMessage(
        text: 'Favori etkinlikleriniz:\n\n$list\n\nAşağıdan direkt koltuk seçimine geçebilirsiniz:',
        isUser: false,
        suggestedEvents: favs,
      );
    }

    // 4) Bütçe filtresi (örn. "500 tl altı" veya "ucuz")
    final budgetRegex = RegExp(r'(\d{3,4})');
    final numMatch = budgetRegex.firstMatch(q);
    if (q.contains('ucuz') || q.contains('ekonomik') || q.contains('bütçe') || q.contains('altı') || q.contains('altinda') || numMatch != null) {
      final limit = numMatch != null ? (int.tryParse(numMatch.group(1)!) ?? 500) : 450;
      final affordable = appState.events.where((e) => e.price <= limit).toList();
      if (affordable.isEmpty) {
        return AiChatMessage(
          text: '₺$limit ve altında şu an etkinlik bulunmuyor. En uygun fiyatlı etkinliğimiz ₺350 ile Doğu Demirkol!',
          isUser: false,
          suggestedEvents: [appState.events[2]],
        );
      }
      final lines = affordable.map((e) => '• ${e.title} — ₺${e.price} (${e.date}, ${e.venue})').join('\n');
      return AiChatMessage(
        text: '₺$limit bütçenize uygun ${affordable.length} etkinlik buldum:\n\n$lines',
        isUser: false,
        suggestedEvents: affordable,
      );
    }

    // 5) Kategori bazlı öneriler
    if (q.contains('konser') || q.contains('müzik')) {
      final music = appState.events.where((e) => e.category == 'Müzik').toList();
      final lines = music.map((e) => '• ${e.title} — ${e.date} ${e.time} (${e.venue}, ₺${e.price})').join('\n');
      return AiChatMessage(
        text: 'Yaklaşan konser önerilerim:\n\n$lines',
        isUser: false,
        suggestedEvents: music,
      );
    }

    if (q.contains('tiyatro')) {
      final theater = appState.events.where((e) => e.category == 'Tiyatro').toList();
      return AiChatMessage(
        text: 'Tiyatro tutkunları için **Amadeus** harika bir seçim! 24 Ekim 20:30\'da Zorlu PSM\'de (₺600).',
        isUser: false,
        suggestedEvents: theater,
      );
    }

    if (q.contains('sahne') || q.contains('komedi') || q.contains('stand')) {
      final stage = appState.events.where((e) => e.category == 'Sahne').toList();
      return AiChatMessage(
        text: 'Keyifli bir akşam için **Doğu Demirkol** gösterisini öneririm! 29 Ekim 21:00\'de BKM\'de (₺350).',
        isUser: false,
        suggestedEvents: stage,
      );
    }

    // Varsayılan genel yanıt
    return AiChatMessage(
      text: 'Merhaba ${appState.userName.split(' ').first}! Sana en uygun etkinliği bulabilirim. Bütçeni (ör. "500 TL altı"), sevdiğin türü ("konser", "tiyatro", "sahne") veya aktif biletlerini sorabilirsin.\n\nİşte şu an en popüler etkinlikler:',
      isUser: false,
      suggestedEvents: appState.events.take(2).toList(),
    );
  }
}

final AiAssistantService aiAssistantService = AiAssistantService();
