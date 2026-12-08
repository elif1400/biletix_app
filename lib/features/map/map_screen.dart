import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../core/models/app_models.dart';
import '../../core/services/google_maps_service.dart';
import '../../core/theme/app_theme.dart';
import '../booking/booking_screens.dart';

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
  final MapController _mapController = MapController();

  String _selectedCategory = 'Tümü';
  late EventModel _selectedEvent;
  String _apiKey = '';
  bool _satelliteMode = false;
  double _currentZoom = 13.5;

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

  void _focusEvent(EventModel event, {double zoom = 14.5}) {
    setState(() {
      _selectedEvent = event;
      _currentZoom = zoom;
    });
    _mapController.move(LatLng(event.latitude, event.longitude), zoom);
  }

  void _zoomBy(double delta) {
    final nextZoom = (_currentZoom + delta).clamp(9.0, 18.0);
    setState(() => _currentZoom = nextZoom);
    _mapController.move(_mapController.camera.center, nextZoom);
  }

  void _fitIstanbul() {
    setState(() => _currentZoom = 11.4);
    _mapController.move(const LatLng(41.022, 29.035), 11.4);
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
              'Google Cloud Console üzerinden aldığınız Google Maps API anahtarını kaydedebilirsiniz. Boş bırakıldığında da Google Maps harita katmanı ve yol tarifi çalışmaya devam eder.',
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
                        : 'Standart Google Maps katmanı aktif.',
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

    final tileUrl = _satelliteMode
        ? 'https://mt1.google.com/vt/lyrs=y&x={x}&y={y}&z={z}&hl=tr'
        : 'https://mt1.google.com/vt/lyrs=m&x={x}&y={y}&z={z}&hl=tr';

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
                  onTap: () {
                    setState(() => _selectedCategory = cat);
                    final next = appState.events.where((e) => cat == 'Tümü' || e.category == cat).toList();
                    if (next.isNotEmpty) {
                      _focusEvent(next.first, zoom: cat == 'Tümü' ? 12.2 : 14.5);
                    }
                  },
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
          // Canlı İnteraktif Google Maps Alanı
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  children: [
                    FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: LatLng(_selectedEvent.latitude, _selectedEvent.longitude),
                        initialZoom: _currentZoom,
                        minZoom: 9,
                        maxZoom: 18,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: tileUrl,
                          userAgentPackageName: 'com.example.biletix_app',
                        ),
                        MarkerLayer(
                          markers: filteredEvents.map((event) {
                            final isSelected = event.id == _selectedEvent.id;
                            return Marker(
                              point: LatLng(event.latitude, event.longitude),
                              width: isSelected ? 150 : 120,
                              height: 54,
                              alignment: Alignment.topCenter,
                              child: GestureDetector(
                                onTap: () => _focusEvent(event),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AnimatedContainer(
                                      duration: const Duration(milliseconds: 200),
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: isSelected ? AppColors.primary : Colors.white,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: isSelected ? Colors.white : event.accentColor,
                                          width: 2,
                                        ),
                                        boxShadow: const [
                                          BoxShadow(
                                            color: Color(0x33000000),
                                            blurRadius: 8,
                                            offset: Offset(0, 3),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            event.icon,
                                            size: 15,
                                            color: isSelected ? Colors.white : event.accentColor,
                                          ),
                                          const SizedBox(width: 5),
                                          Flexible(
                                            child: Text(
                                              '₺${event.price}',
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w800,
                                                color: isSelected ? Colors.white : AppColors.textPrimary,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      Icons.arrow_drop_down_rounded,
                                      size: 20,
                                      color: isSelected ? AppColors.primary : event.accentColor,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                    // Sol Üst: Harita / Uydu Geçişi & İstanbul Genel Görünüm
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Row(
                        children: [
                          _MapControlPill(
                            icon: _satelliteMode ? Icons.map_rounded : Icons.satellite_alt_rounded,
                            label: _satelliteMode ? 'Harita' : 'Uydu',
                            onTap: () => setState(() => _satelliteMode = !_satelliteMode),
                          ),
                          const SizedBox(width: 8),
                          _MapControlPill(
                            icon: Icons.public_rounded,
                            label: 'İstanbul',
                            onTap: _fitIstanbul,
                          ),
                        ],
                      ),
                    ),
                    // Sağ Alt: Zoom +/- Kontrolleri
                    Positioned(
                      right: 12,
                      bottom: 12,
                      child: Column(
                        children: [
                          _ZoomBtn(icon: Icons.add_rounded, onTap: () => _zoomBy(1.2)),
                          const SizedBox(height: 6),
                          _ZoomBtn(icon: Icons.remove_rounded, onTap: () => _zoomBy(-1.2)),
                        ],
                      ),
                    ),
                  ],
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
                  onTap: () => _focusEvent(event),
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

class _MapControlPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _MapControlPill({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 3,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: AppColors.primary),
              const SizedBox(width: 5),
              Text(
                label,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ZoomBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ZoomBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 3,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(icon, size: 20, color: AppColors.textPrimary),
        ),
      ),
    );
  }
}
