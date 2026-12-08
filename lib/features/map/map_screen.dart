import 'package:flutter/material.dart';
import '../../core/models/app_models.dart';
import '../../core/services/google_maps_service.dart';
import '../../core/theme/app_theme.dart';
import '../booking/booking_screens.dart';
import 'maps_embed_stub.dart' if (dart.library.js_interop) 'maps_embed_web.dart' as maps_view;

class MapScreen extends StatefulWidget {
  final EventModel? initialEvent;
  final bool showBackButton;

  const MapScreen({
    super.key,
    this.initialEvent,
    this.showBackButton = false,
  });

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final List<String> _categories = const ['Tümü', 'Müzik', 'Tiyatro', 'Sahne'];
  String _selectedCategory = 'Tümü';
  late EventModel _selectedEvent;
  String _apiKey = '';

  @override
  void initState() {
    super.initState();
    _selectedEvent = widget.initialEvent ?? appState.events.first;
    _loadApiKey();
  }

  Future<void> _loadApiKey() async {
    final key = await googleMapsService.getApiKey();
    if (!mounted) return;
    setState(() => _apiKey = key);
  }

  Future<void> _openApiKeyDialog() async {
    final ctrl = TextEditingController(text: _apiKey);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Google Maps API Anahtarı', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Google Cloud Console üzerinden aldığınız Maps Embed API anahtarını girerseniz resmi Google Maps Embed API v1 aktif olur. Boş bırakırsanız standart interaktif Google Maps görünümü kullanılır.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              obscureText: true,
              decoration: const InputDecoration(
                hintText: 'AIzaSy...',
                labelText: 'Google Maps API Key',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              await googleMapsService.saveApiKey(ctrl.text);
              final updated = await googleMapsService.getApiKey();
              if (!mounted) return;
              setState(() => _apiKey = updated);
              if (ctx.mounted) Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    updated.isNotEmpty
                        ? 'Google Maps API anahtarı kaydedildi!'
                        : 'Standart Google Maps görünümü aktif.',
                  ),
                ),
              );
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
    ctrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredEvents = appState.events.where((e) {
      return _selectedCategory == 'Tümü' || e.category == _selectedCategory;
    }).toList();

    if (filteredEvents.isNotEmpty && !filteredEvents.any((e) => e.id == _selectedEvent.id)) {
      _selectedEvent = filteredEvents.first;
    }

    final embedUrl = googleMapsService.buildEmbedUrl(
      latitude: _selectedEvent.latitude,
      longitude: _selectedEvent.longitude,
      venueName: _selectedEvent.venue,
      apiKey: _apiKey,
    );

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: widget.showBackButton,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.map_rounded, color: AppColors.primary, size: 18),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Etkinlik Haritası', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                Text(
                  _apiKey.isNotEmpty ? 'Google Maps API Aktif' : 'Google Maps • İstanbul',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: _apiKey.isNotEmpty ? AppColors.success : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Google Maps API Anahtarı',
            icon: Icon(
              Icons.key_rounded,
              color: _apiKey.isNotEmpty ? AppColors.success : AppColors.primary,
            ),
            onPressed: _openApiKeyDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          // Kategori Chipleri
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = _categories[index];
                final selected = cat == _selectedCategory;
                return GestureDetector(
                  onTap: () => setState(() => _selectedCategory = cat),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected ? AppColors.darkCard : AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: selected ? AppColors.darkCard : AppColors.border),
                    ),
                    child: Text(
                      cat,
                      style: TextStyle(
                        color: selected ? Colors.white : AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          // Canlı Google Maps Alanı
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: maps_view.buildGoogleMapsEmbedView(
                    embedUrl: embedUrl,
                    venueName: _selectedEvent.venue,
                    latitude: _selectedEvent.latitude,
                    longitude: _selectedEvent.longitude,
                    onOpenDirections: () => googleMapsService.openDirections(
                      latitude: _selectedEvent.latitude,
                      longitude: _selectedEvent.longitude,
                      venueName: _selectedEvent.venue,
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Seçili Mekan Bilgi & Aksiyon Kartı
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: _selectedEvent.accentColor.withAlpha(30),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(_selectedEvent.icon, color: _selectedEvent.accentColor, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _selectedEvent.title,
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _selectedEvent.address,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '₺${_selectedEvent.price}',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.primary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => googleMapsService.openDirections(
                            latitude: _selectedEvent.latitude,
                            longitude: _selectedEvent.longitude,
                            venueName: _selectedEvent.venue,
                          ),
                          icon: const Icon(Icons.directions_rounded, size: 18),
                          label: const Text('Yol Tarifi', style: TextStyle(fontWeight: FontWeight.w700)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(vertical: 11),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => SeatSelectionScreen(event: _selectedEvent)),
                          ),
                          icon: const Icon(Icons.event_seat_rounded, size: 18),
                          label: const Text('Koltuk Seç', style: TextStyle(fontWeight: FontWeight.w700)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(vertical: 11),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          // Mekan Seçici Yatay Liste
          SizedBox(
            height: 76,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              scrollDirection: Axis.horizontal,
              itemCount: filteredEvents.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final event = filteredEvents[index];
                final isSelected = event.id == _selectedEvent.id;
                return GestureDetector(
                  onTap: () => setState(() => _selectedEvent = event),
                  child: Container(
                    width: 190,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primaryLight : AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : AppColors.border,
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          event.venue,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: isSelected ? AppColors.primary : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${event.title} • ${event.date}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
