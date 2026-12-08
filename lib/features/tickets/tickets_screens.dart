import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/models/app_models.dart';
import '../../core/services/ticket_pdf_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';

// EKRAN 5: Biletlerim
class MyTicketsScreen extends StatefulWidget {
  const MyTicketsScreen({super.key});

  @override
  State<MyTicketsScreen> createState() => _MyTicketsScreenState();
}

class _MyTicketsScreenState extends State<MyTicketsScreen> {
  bool _showActive = true;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final list = appState.tickets.where((t) => t.isActive == _showActive).toList();

        return Scaffold(
          appBar: AppBar(title: const Text('Biletlerim'), automaticallyImplyLeading: false),
          body: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(
              children: [
                // Aktif / Geçmiş Biletler Sekmesi
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _TabPill(
                          label: 'Aktif Biletler',
                          selected: _showActive,
                          onTap: () => setState(() => _showActive = true),
                        ),
                      ),
                      Expanded(
                        child: _TabPill(
                          label: 'Geçmiş Biletler',
                          selected: !_showActive,
                          onTap: () => setState(() => _showActive = false),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.separated(
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final ticket = list[index];
                      return InkWell(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => TicketDetailQrScreen(ticket: ticket)),
                        ),
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 54,
                                height: 54,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryLight,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(Icons.confirmation_number_rounded, color: AppColors.primary, size: 28),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            ticket.title,
                                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: ticket.isActive ? AppColors.successLight : AppColors.border,
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            ticket.isActive ? 'ONAYLANDI' : 'TAMAMLANDI',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w800,
                                              color: ticket.isActive ? AppColors.success : AppColors.textSecondary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(ticket.dateTime, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                                    const SizedBox(height: 2),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(ticket.venue, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                                        Text(
                                          '₺${ticket.price}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.primary,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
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
          ),
        );
      },
    );
  }
}

class _TabPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabPill({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : AppColors.textSecondary,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

// EKRAN 6: Aktif Bilet Detayı & QR Kod
class TicketDetailQrScreen extends StatelessWidget {
  final TicketModel ticket;
  const TicketDetailQrScreen({super.key, required this.ticket});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Biletlerim')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              // Mavi Üst Bilet Başlığı
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(21)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        ticket.category,
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      ticket.title,
                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: _DetailField(label: 'TARİH & SAAT', value: ticket.dateTime)),
                        Expanded(child: _DetailField(label: 'MEKAN', value: ticket.venue)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(child: _DetailField(label: 'KOLTUK', value: ticket.seatInfo)),
                        Expanded(child: _DetailField(label: 'GİRİŞ KAPISI', value: ticket.gate)),
                      ],
                    ),
                  ],
                ),
              ),
              const TicketCutoutDivider(),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 22),
                child: Column(
                  children: [
                    FakeQrCode(size: 170, data: ticket.qrPayload),
                    const SizedBox(height: 10),
                    Text(
                      'Bilet Kodu: ${ticket.ticketCode}',
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 16),
                    PrimaryButton(
                      label: appState.tr('Bileti İndir (PDF)', 'Download Ticket (PDF)'),
                      icon: Icons.picture_as_pdf_rounded,
                      onPressed: () async {
                        await ticketPdfService.downloadTicketPdf(
                          ticket,
                          holderName: appState.userName,
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    SecondaryButton(
                      label: appState.tr('Bileti Paylaş (Kopyala)', 'Share Ticket (Copy)'),
                      icon: Icons.share_rounded,
                      onPressed: () async {
                        final shareText =
                            '🎟️ BİLETİXX Dijital Bilet\n'
                            'Etkinlik: ${ticket.title}\n'
                            'Tarih: ${ticket.dateTime}\n'
                            'Mekan: ${ticket.venue}\n'
                            'Koltuk: ${ticket.seatInfo} (${ticket.gate})\n'
                            'Kod: ${ticket.ticketCode}';
                        await Clipboard.setData(ClipboardData(text: shareText));
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              appState.tr('Bilet bilgileri panoya kopyalandı!', 'Ticket details copied to clipboard!'),
                            ),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      },
                    ),
                    if (ticket.isActive) ...[
                      const SizedBox(height: 10),
                      SecondaryButton(
                        label: appState.tr('Bileti İptal Et / İade Al', 'Cancel & Refund Ticket'),
                        icon: Icons.cancel_outlined,
                        bgColor: AppColors.errorLight,
                        textColor: AppColors.error,
                        onPressed: () async {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: Text(
                                appState.tr('Bilet İptali', 'Cancel Ticket'),
                                style: const TextStyle(fontWeight: FontWeight.w800),
                              ),
                              content: Text(
                                appState.tr(
                                  '${ticket.title} biletinizi iptal etmek istediğinize emin misiniz? ₺${ticket.price} tutarı kayıtlı kartınıza iade edilecektir.',
                                  'Are you sure you want to cancel ${ticket.title}? ₺${ticket.price} will be refunded.',
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: Text(appState.tr('Vazgeç', 'Keep')),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.error,
                                    foregroundColor: Colors.white,
                                  ),
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: Text(appState.tr('İptal Et', 'Cancel Ticket')),
                                ),
                              ],
                            ),
                          );
                          if (confirmed == true) {
                            appState.cancelTicket(ticket.id);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  appState.tr(
                                    'Bilet iptal edildi ve iade sürecine alındı.',
                                    'Ticket cancelled and refund initiated.',
                                  ),
                                ),
                                backgroundColor: AppColors.success,
                              ),
                            );
                            Navigator.pop(context);
                          }
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailField extends StatelessWidget {
  final String label;
  final String value;
  const _DetailField({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
        const SizedBox(height: 3),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
      ],
    );
  }
}