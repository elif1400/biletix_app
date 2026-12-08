import 'package:flutter/material.dart';
import '../../core/models/app_models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../booking/booking_screens.dart';
import '../map/map_screen.dart';

class EventDetailScreen extends StatefulWidget {
  final EventModel event;
  const EventDetailScreen({super.key, required this.event});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  final TextEditingController _commentCtrl = TextEditingController();
  int _selectedRating = 5;

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  void _submitReview() {
    final text = _commentCtrl.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(appState.tr('Lütfen yorumunuzu yazın.', 'Please write your review.'))),
      );
      return;
    }
    appState.addReview(
      eventId: widget.event.id,
      rating: _selectedRating,
      comment: text,
    );
    _commentCtrl.clear();
    setState(() => _selectedRating = 5);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(appState.tr('Yorumunuz kaydedildi!', 'Your review has been saved!')),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final surface = AppColors.surfaceOf(context);
    final border = AppColors.borderOf(context);
    final textPrimary = AppColors.textPrimaryOf(context);
    final textSecondary = AppColors.textSecondaryOf(context);

    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final isFav = appState.favoriteIds.contains(event.id);
        final reviews = appState.reviewsFor(event.id);
        final avgRating = appState.averageRatingFor(event.id);

        return Scaffold(
          appBar: AppBar(
            title: Text(appState.tr('Etkinlik Detayı', 'Event Details')),
            actions: [
              IconButton(
                icon: Icon(
                  isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: isFav ? AppColors.error : textPrimary,
                ),
                onPressed: () => appState.toggleFavorite(event.id),
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Hero Banner
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppColors.darkCard, event.accentColor],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.white24,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    event.category.toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.black26,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.star_rounded, color: AppColors.warning, size: 16),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${avgRating.toStringAsFixed(1)} (${reviews.length})',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Icon(event.icon, color: Colors.white, size: 38),
                            const SizedBox(height: 10),
                            Text(
                              event.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${event.date} • ${event.time} • ${event.venue}',
                              style: const TextStyle(color: Colors.white70, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Bilgi Kartları (Kapı Açılış, Yaş Sınırı, Saat)
                      Row(
                        children: [
                          Expanded(
                            child: _InfoPill(
                              icon: Icons.door_front_door_outlined,
                              label: appState.tr('Kapı Açılış', 'Doors Open'),
                              value: event.doorOpen,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _InfoPill(
                              icon: Icons.schedule_rounded,
                              label: appState.tr('Başlangıç', 'Start Time'),
                              value: event.time,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _InfoPill(
                              icon: Icons.verified_user_outlined,
                              label: appState.tr('Yaş Sınırı', 'Age Limit'),
                              value: event.ageLimit,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        appState.tr('Etkinlik Hakkında', 'About Event'),
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: textPrimary),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        event.description,
                        style: TextStyle(fontSize: 13.5, height: 1.55, color: textSecondary),
                      ),
                      const SizedBox(height: 18),
                      // Mekan & Harita Kartı
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: border),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.location_on_rounded, color: AppColors.primary, size: 22),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    event.venue,
                                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: textPrimary),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    event.address,
                                    style: TextStyle(fontSize: 11.5, color: textSecondary),
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => MapScreen(initialEvent: event, showBackButton: true),
                                ),
                              ),
                              child: Text(
                                appState.tr('Haritada Gör', 'View Map'),
                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Yorumlar & Puanlama
                      Text(
                        appState.tr('Değerlendirmeler (${reviews.length})', 'Reviews (${reviews.length})'),
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: textPrimary),
                      ),
                      const SizedBox(height: 10),
                      // Yorum Yazma Kutusu
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  appState.tr('Puanın:', 'Your rating:'),
                                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: textSecondary),
                                ),
                                const SizedBox(width: 8),
                                ...List.generate(5, (i) {
                                  final star = i + 1;
                                  return GestureDetector(
                                    onTap: () => setState(() => _selectedRating = star),
                                    child: Icon(
                                      star <= _selectedRating ? Icons.star_rounded : Icons.star_border_rounded,
                                      color: AppColors.warning,
                                      size: 24,
                                    ),
                                  );
                                }),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _commentCtrl,
                                    decoration: InputDecoration(
                                      hintText: appState.tr('Etkinlik hakkında yorum yaz...', 'Write a review...'),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: _submitReview,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  child: Text(
                                    appState.tr('Gönder', 'Post'),
                                    style: const TextStyle(fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (reviews.isEmpty)
                        Text(
                          appState.tr('Henüz yorum yok. İlk yorumu sen yaz!', 'No reviews yet. Be the first!'),
                          style: TextStyle(fontSize: 13, color: textSecondary),
                        )
                      else
                        ...reviews.map(
                          (rev) => Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      rev.authorName,
                                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: textPrimary),
                                    ),
                                    Row(
                                      children: [
                                        const Icon(Icons.star_rounded, color: AppColors.warning, size: 15),
                                        const SizedBox(width: 3),
                                        Text(
                                          '${rev.rating}.0 • ${rev.dateLabel}',
                                          style: TextStyle(fontSize: 11, color: textSecondary),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(rev.comment, style: TextStyle(fontSize: 13, color: textSecondary)),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              // Alt Satın Alma Barı
              Container(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                decoration: BoxDecoration(
                  color: surface,
                  border: Border(top: BorderSide(color: border)),
                ),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          appState.tr('Başlangıç Fiyatı', 'Starting from'),
                          style: TextStyle(fontSize: 11.5, color: textSecondary),
                        ),
                        Text(
                          '₺${event.price}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: PrimaryButton(
                        label: appState.tr('Koltuk Seç', 'Select Seats'),
                        icon: Icons.event_seat_rounded,
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => SeatSelectionScreen(event: event)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _InfoPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoPill({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 10.5, color: AppColors.textSecondaryOf(context))),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: AppColors.textPrimaryOf(context)),
          ),
        ],
      ),
    );
  }
}
