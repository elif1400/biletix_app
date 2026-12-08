import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/models/app_models.dart';
import '../../core/services/firestore_sync_service.dart';
import '../../core/services/ticket_pdf_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../main_wrapper.dart';
import '../map/map_screen.dart';

// EKRAN 12: Koltuk Seçimi
class SeatSelectionScreen extends StatefulWidget {
  final EventModel event;
  const SeatSelectionScreen({super.key, required this.event});

  @override
  State<SeatSelectionScreen> createState() => _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends State<SeatSelectionScreen> {
  String _selectedTier = 'VIP';
  late Set<String> _occupiedSeats;
  final Set<String> _selectedSeats = {};
  final List<String> _rows = ['A', 'B', 'C', 'D', 'E'];
  StreamSubscription<Set<String>>? _seatsSub;

  @override
  void initState() {
    super.initState();
    _occupiedSeats = Set<String>.from(appState.occupiedSeatsFor(widget.event.id));
    // Varsayılan olarak müsait ilk 2 koltuğu seç
    for (final seat in ['A-4', 'A-5', 'B-1', 'C-3']) {
      if (!_occupiedSeats.contains(seat) && _selectedSeats.length < 2) {
        _selectedSeats.add(seat);
      }
    }
    _seatsSub = firestoreSyncService.watchOccupiedSeats(widget.event.id).listen((cloudSeats) {
      if (!mounted) return;
      setState(() {
        _occupiedSeats = {...appState.occupiedSeatsFor(widget.event.id), ...cloudSeats};
        _selectedSeats.removeWhere(_occupiedSeats.contains);
      });
    });
  }

  @override
  void dispose() {
    _seatsSub?.cancel();
    super.dispose();
  }

  int get _unitPrice => _selectedTier == 'VIP'
      ? widget.event.price
      : _selectedTier == 'Tribün'
          ? (widget.event.price * 0.8).round()
          : (widget.event.price * 0.6).round();

  String get _seatSummaryText {
    if (_selectedSeats.isEmpty) return 'Koltuk seçilmedi';
    final sorted = _selectedSeats.toList()..sort();
    return sorted.map((s) => 'Sıra ${s.split('-')[0]} • ${s.split('-')[1]}').join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final total = _selectedSeats.length * _unitPrice;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            const Text('Koltuk Seçimi', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            Text(widget.event.title, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Mekanı Haritada Gör',
            icon: const Icon(Icons.location_on_outlined, color: AppColors.primary),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MapScreen(initialEvent: widget.event, showBackButton: true),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 8),
          // Kategori Sekmesi
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: ['VIP', 'Tribün', 'Ekonomi'].map((tier) {
                  final active = _selectedTier == tier;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedTier = tier),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: active ? AppColors.primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          tier,
                          style: TextStyle(
                            color: active ? Colors.white : AppColors.textSecondary,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Renk Açıklaması
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              _LegendDot(color: AppColors.surface, border: AppColors.border, label: 'Boş'),
              SizedBox(width: 20),
              _LegendDot(color: AppColors.primary, border: AppColors.primary, label: 'Seçili'),
              SizedBox(width: 20),
              _LegendDot(color: Color(0xFFD1D5DB), border: Color(0xFFD1D5DB), label: 'Dolu'),
            ],
          ),
          const SizedBox(height: 20),
          // Kavisli SAHNE Çizimi
          SizedBox(
            height: 46,
            width: 260,
            child: CustomPaint(
              painter: _StagePainter(),
              child: const Center(
                child: Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Text(
                    'SAHNE',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 3,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          // Koltuk Matrisi
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: _rows.map((row) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          child: Text(
                            row,
                            style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                          ),
                        ),
                        ...List.generate(7, (idx) {
                          final seatNum = idx + 1;
                          final key = '$row-$seatNum';
                          final isOccupied = _occupiedSeats.contains(key);
                          final isSelected = _selectedSeats.contains(key);

                          return GestureDetector(
                            onTap: isOccupied
                                ? null
                                : () {
                                    setState(() {
                                      if (isSelected) {
                                        _selectedSeats.remove(key);
                                      } else {
                                        _selectedSeats.add(key);
                                      }
                                    });
                                  },
                            child: Container(
                              width: 34,
                              height: 34,
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isOccupied
                                    ? const Color(0xFFD1D5DB)
                                    : isSelected
                                        ? AppColors.primary
                                        : AppColors.surface,
                                borderRadius: BorderRadius.circular(9),
                                border: Border.all(
                                  color: isOccupied
                                      ? const Color(0xFFD1D5DB)
                                      : isSelected
                                          ? AppColors.primary
                                          : AppColors.border,
                                ),
                              ),
                              child: Text(
                                '$seatNum',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: isOccupied || isSelected ? Colors.white : AppColors.textPrimary,
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          // Alt Özet Kartı
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              boxShadow: [BoxShadow(color: Color(0x14000000), blurRadius: 16, offset: Offset(0, -4))],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Seçilen Koltuklar', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                          const SizedBox(height: 2),
                          Text(
                            _seatSummaryText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '₺$total',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.primary),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                PrimaryButton(
                  label: 'Ödemeye Geç (${_selectedSeats.length} Bilet)',
                  onPressed: () {
                    if (_selectedSeats.isEmpty) return;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CartSummaryScreen(
                          event: widget.event,
                          seatLabel: _seatSummaryText,
                          seatKeys: _selectedSeats.toList(),
                          ticketCount: _selectedSeats.length,
                          ticketTotal: total,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StagePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(0, size.height * 0.7)
      ..quadraticBezierTo(size.width / 2, 0, size.width, size.height * 0.7);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final Color border;
  final String label;

  const _LegendDot({required this.color, required this.border, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: border),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }
}

// EKRAN 15: Sepetim & Özet
class CartSummaryScreen extends StatefulWidget {
  final EventModel event;
  final String seatLabel;
  final List<String> seatKeys;
  final int ticketCount;
  final int ticketTotal;

  const CartSummaryScreen({
    super.key,
    required this.event,
    required this.seatLabel,
    this.seatKeys = const [],
    required this.ticketCount,
    required this.ticketTotal,
  });

  @override
  State<CartSummaryScreen> createState() => _CartSummaryScreenState();
}

class _CartSummaryScreenState extends State<CartSummaryScreen> {
  final _promoCtrl = TextEditingController();
  int _discount = 0;
  int _remainingSeconds = 600;
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds <= 1) {
        timer.cancel();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Rezervasyon süresi doldu, lütfen koltukları tekrar seçin.'),
            backgroundColor: AppColors.error,
          ),
        );
        Navigator.pop(context);
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _promoCtrl.dispose();
    super.dispose();
  }

  String get _formattedTimer {
    final m = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    const serviceFee = 45;
    final grandTotal = max(0, widget.ticketTotal + serviceFee - _discount);

    return Scaffold(
      appBar: AppBar(title: const Text('Sepetim & Özet')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 10 Dakikalık Rezervasyon Geri Sayım Bandı
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: _remainingSeconds < 120 ? AppColors.errorLight : AppColors.primaryLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.timer_outlined,
                    size: 18,
                    color: _remainingSeconds < 120 ? AppColors.error : AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Koltuklarınız sizin için ayrıldı • $_formattedTimer',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: _remainingSeconds < 120 ? AppColors.error : AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.darkCard,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(widget.event.icon, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.event.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                        const SizedBox(height: 4),
                        Text(
                          '${widget.event.date} • ${widget.event.venue}',
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.seatLabel,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary),
                        ),
                      ],
                    ),
                  ),
                  Text('₺${widget.ticketTotal}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // İndirim Kodu
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _promoCtrl,
                    decoration: const InputDecoration(hintText: 'İndirim Kodu (Örn: BISET20)'),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      if (_promoCtrl.text.trim().isNotEmpty) {
                        setState(() => _discount = 50);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryLight,
                      foregroundColor: AppColors.primary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text('Uygula', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  _PriceRow(label: 'Bilet Tutarı (${widget.ticketCount} Adet)', value: '₺${widget.ticketTotal}'),
                  const SizedBox(height: 10),
                  const _PriceRow(label: 'Hizmet Bedeli', value: '₺$serviceFee'),
                  if (_discount > 0) ...[
                    const SizedBox(height: 10),
                    _PriceRow(label: 'Kupon İndirimi', value: '-₺$_discount', valueColor: AppColors.success),
                  ],
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(color: AppColors.border),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Toplam Tutar', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      Text(
                        '₺$grandTotal',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: AppColors.primary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Spacer(),
            PrimaryButton(
              label: 'Ödemeyi Tamamla (₺$grandTotal)',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CheckoutMethodScreen(
                    event: widget.event,
                    seatLabel: widget.seatLabel,
                    seatKeys: widget.seatKeys,
                    ticketCount: widget.ticketCount,
                    totalAmount: grandTotal,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _PriceRow({required this.label, required this.value, this.valueColor = AppColors.textPrimary});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
        Text(value, style: TextStyle(color: valueColor, fontWeight: FontWeight.w700, fontSize: 14)),
      ],
    );
  }
}

// EKRAN 13: Ödeme Yöntemi Seçimi
class CheckoutMethodScreen extends StatefulWidget {
  final EventModel event;
  final String seatLabel;
  final List<String> seatKeys;
  final int ticketCount;
  final int totalAmount;

  const CheckoutMethodScreen({
    super.key,
    required this.event,
    required this.seatLabel,
    this.seatKeys = const [],
    required this.ticketCount,
    required this.totalAmount,
  });

  @override
  State<CheckoutMethodScreen> createState() => _CheckoutMethodScreenState();
}

class _CheckoutMethodScreenState extends State<CheckoutMethodScreen> {
  String _selectedCardId = 'c1';
  bool _sendSms = true;

  void _completeOrder(BuildContext context) {
    final code = '#BLTX-${100000 + Random().nextInt(899999)}';
    final newTicket = TicketModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      eventId: widget.event.id,
      title: widget.event.title,
      category: widget.event.category.toUpperCase(),
      dateTime: '${widget.event.date}, ${widget.event.time}',
      venue: widget.event.venue,
      seatInfo: widget.seatLabel,
      seatKeys: widget.seatKeys,
      gate: 'Kapı B',
      ticketCode: code,
      price: widget.totalAmount,
      isActive: true,
    );
    appState.addTicket(newTicket);
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => DigitalTicketSuccessScreen(ticket: newTicket)),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ödeme Yöntemi'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.verified_user_rounded, color: AppColors.success),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${widget.event.title} (${widget.ticketCount} Bilet)',
                    style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary),
                  ),
                  Text(
                    '₺${widget.totalAmount},00',
                    style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.primary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'KAYITLI KARTLARLA ÖDE',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 10),
            ...appState.cards.map((card) {
              final selected = _selectedCardId == card.id;
              return GestureDetector(
                onTap: () => setState(() => _selectedCardId = card.id),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: selected ? AppColors.primary : AppColors.border, width: selected ? 1.5 : 1),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        selected ? Icons.radio_button_checked : Icons.radio_button_off,
                        color: selected ? AppColors.primary : AppColors.textSecondary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${card.brand} •••• ${card.last4}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      if (card.isDefault)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text('Varsayılan', style: TextStyle(fontSize: 11, color: AppColors.primary)),
                        ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 6),
            const TextField(
              keyboardType: TextInputType.number,
              maxLength: 3,
              decoration: InputDecoration(
                hintText: 'Seçili Kart CVC Kodu (•••)',
                counterText: '',
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'YENİ KART / DİĞER YÖNTEM',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 10),
            SecondaryButton(
              label: '+ Başka Bir Kart İle Öde',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CardPaymentScreen(
                    event: widget.event,
                    seatLabel: widget.seatLabel,
                    seatKeys: widget.seatKeys,
                    totalAmount: widget.totalAmount,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Checkbox(
                  value: _sendSms,
                  activeColor: AppColors.primary,
                  onChanged: (v) => setState(() => _sendSms = v ?? true),
                ),
                const Expanded(
                  child: Text('Bileti e-posta ve SMS olarak gönder', style: TextStyle(fontSize: 13)),
                ),
              ],
            ),
            const Spacer(),
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Toplam Ödenecek', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    Text(
                      '₺${widget.totalAmount},00',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: PrimaryButton(
                    label: 'Ödemeyi Onayla',
                    onPressed: () => _completeOrder(context),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// EKRAN 14: Ödeme Bilgileri (Yeni Kart Girişi)
class CardPaymentScreen extends StatefulWidget {
  final EventModel event;
  final String seatLabel;
  final List<String> seatKeys;
  final int totalAmount;

  const CardPaymentScreen({
    super.key,
    required this.event,
    required this.seatLabel,
    this.seatKeys = const [],
    required this.totalAmount,
  });

  @override
  State<CardPaymentScreen> createState() => _CardPaymentScreenState();
}

class _CardPaymentScreenState extends State<CardPaymentScreen> {
  final _nameCtrl = TextEditingController(text: 'AHMET YILMAZ');
  final _numberCtrl = TextEditingController(text: '4543 1234 5678 4582');
  final _expiryCtrl = TextEditingController(text: '12/28');
  bool _saveCard = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ödeme Bilgileri'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.verified_user_rounded, color: AppColors.success),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Canlı Kredi Kartı Önizlemesi
            Container(
              width: double.infinity,
              height: 175,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, Color(0xFF312E81)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Icon(Icons.credit_card_rounded, color: Colors.white, size: 30),
                      Text('BİLETİXX PAY', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
                    ],
                  ),
                  Text(
                    _numberCtrl.text.isEmpty ? '•••• •••• •••• ••••' : _numberCtrl.text,
                    style: const TextStyle(color: Colors.white, fontSize: 19, letterSpacing: 1.8, fontWeight: FontWeight.w700),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _nameCtrl.text.toUpperCase(),
                        style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        _expiryCtrl.text,
                        style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _nameCtrl,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(labelText: 'Kart Üzerindeki İsim'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _numberCtrl,
              onChanged: (_) => setState(() {}),
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Kart Numarası'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _expiryCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(labelText: 'Son Kullanma (AA/YY)'),
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: TextField(
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: 'CVC / CVV'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: AppColors.primary,
              title: const Text('Kartımı sonraki ödemeler için kaydet', style: TextStyle(fontSize: 13)),
              value: _saveCard,
              onChanged: (v) => setState(() => _saveCard = v),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              label: 'Ödemeyi Yap (₺${widget.totalAmount},00)',
              onPressed: () {
                final cleanNum = _numberCtrl.text.replaceAll(' ', '');
                final last4 = cleanNum.length >= 4 ? cleanNum.substring(cleanNum.length - 4) : '4582';
                if (_saveCard) {
                  appState.addCard(
                    SavedCardModel(
                      id: DateTime.now().toString(),
                      brand: 'Visa',
                      last4: last4,
                      holder: _nameCtrl.text,
                      expiry: _expiryCtrl.text,
                    ),
                  );
                }
                final ticket = TicketModel(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  eventId: widget.event.id,
                  title: widget.event.title,
                  category: widget.event.category.toUpperCase(),
                  dateTime: '${widget.event.date}, ${widget.event.time}',
                  venue: widget.event.venue,
                  seatInfo: widget.seatLabel,
                  seatKeys: widget.seatKeys,
                  gate: 'Kapı A',
                  ticketCode: '#BLTX-${100000 + Random().nextInt(899999)}',
                  price: widget.totalAmount,
                );
                appState.addTicket(ticket);
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => DigitalTicketSuccessScreen(ticket: ticket)),
                  (_) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// EKRAN 16: Dijital Biletiniz (Ödeme Sonrası QR Ekranı)
class DigitalTicketSuccessScreen extends StatelessWidget {
  final TicketModel ticket;
  const DigitalTicketSuccessScreen({super.key, required this.ticket});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dijital Biletiniz'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const MainWrapper(initialIndex: 2)),
            (_) => false,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 10 Dakikalık Rezervasyon Geri Sayım Bandı
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: _remainingSeconds < 120 ? AppColors.errorLight : AppColors.primaryLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.timer_outlined,
                    size: 18,
                    color: _remainingSeconds < 120 ? AppColors.error : AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Koltuklarınız sizin için ayrıldı • $_formattedTimer',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: _remainingSeconds < 120 ? AppColors.error : AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.successLight,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.circle, size: 10, color: AppColors.success),
                  SizedBox(width: 6),
                  Text('ONAYLANDI', style: TextStyle(color: AppColors.success, fontWeight: FontWeight.w800, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(
                      color: AppColors.darkCard,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(21)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ticket.category,
                          style: const TextStyle(color: AppColors.warning, fontWeight: FontWeight.w800, fontSize: 11),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          ticket.title,
                          style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(child: _DarkInfo(label: 'TARİH', value: ticket.dateTime)),
                            Expanded(child: _DarkInfo(label: 'MEKAN', value: ticket.venue)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(child: _DarkInfo(label: 'KOLTUK', value: ticket.seatInfo)),
                            Expanded(child: _DarkInfo(label: 'KOD', value: ticket.ticketCode)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const TicketCutoutDivider(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    child: Column(
                      children: [
                        FakeQrCode(size: 170, data: ticket.qrPayload),
                        const SizedBox(height: 10),
                        Text(
                          ticket.ticketCode,
                          style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    label: 'İndir (PDF)',
                    icon: Icons.download_rounded,
                    color: AppColors.darkCard,
                    onPressed: () async {
                      await ticketPdfService.downloadTicketPdf(
                        ticket,
                        holderName: appState.userName,
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SecondaryButton(
                    label: 'Biletlerime Git',
                    onPressed: () => Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const MainWrapper(initialIndex: 2)),
                      (_) => false,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DarkInfo extends StatelessWidget {
  final String label;
  final String value;
  const _DarkInfo({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    );
  }
}