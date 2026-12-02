import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/app_state.dart';
import '../core/app_colors.dart';
import '../core/models.dart';
import '../core/whatsapp_launcher.dart';
import '../widgets/dn_button.dart';
import '../widgets/dn_card.dart';
import '../widgets/toast.dart';

class TransactionDetailScreen extends StatelessWidget {
  const TransactionDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final tx = args is Transaction ? args : context.read<AppState>().transactions.first;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction Details'),
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, size: 30),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
          child: Column(
            children: [
              DnCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Icon + status + subtitle
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: tx.iconBgColor,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            tx.iconLetter,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: tx.iconFgColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tx.statusLabel,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: tx.statusColor,
                              ),
                            ),
                            Text(
                              '${tx.title} · ${tx.sub}',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _KV(
                      label: 'Amount',
                      value: tx.formattedAmount,
                      valueColor: tx.isCredit
                          ? AppColors.amtPositive
                          : AppColors.textDark,
                      bold: true,
                    ),
                    _KV(
                      label: 'Transaction Fee',
                      value: tx.fee == null ? '—' : '₦${tx.fee}',
                    ),
                    _KV(
                      label: 'Payment Source',
                      value: tx.paymentSource ?? 'Wallet',
                    ),
                    _KV(
                      label: 'Provider Reference',
                      value: tx.providerRef ?? '—',
                    ),
                    _KV(label: 'Phone Number', value: tx.phone),
                    _KV(label: 'Date & Time', value: tx.date),
                    _KV(
                      label: 'Completion Time',
                      value: tx.completedAt ?? '—',
                    ),
                    _KV(
                      label: 'Failure Reason',
                      value: tx.failureReason ?? '—',
                    ),
                    _KV(label: 'Reference ID', value: tx.ref, isLast: true),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              DnPrimaryButton(
                label: 'Share Receipt',
                onPressed: () async {
                  final receipt = _receiptFor(tx);
                  final shared = await WhatsAppLauncher.shareText(receipt);
                  if (!context.mounted) return;
                  showDnToast(
                    context,
                    shared
                        ? 'Receipt shared.'
                        : 'Could not open WhatsApp to share the receipt.',
                  );
                },
              ),
              const SizedBox(height: 10),
              DnOutlinedButton(
                label: 'Report This Transaction',
                onPressed: () => showModalBottomSheet(
                  context: context,
                  builder: (_) => _ReportSheet(tx: tx),
                ),
              ),
              const SizedBox(height: 10),
              DnOutlinedButton(
                label: 'Back',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KV extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final Color? valueColor;
  final bool isLast;

  const _KV({
    required this.label,
    required this.value,
    this.bold = false,
    this.valueColor,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: isLast
          ? null
          : const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.borderRow),
              ),
            ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
              color: valueColor ?? AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}

/// Builds the shareable transaction receipt text.
String _receiptFor(Transaction tx) {
  final buffer = StringBuffer();
  buffer.writeln('DATA NAIJA — TRANSACTION RECEIPT');
  buffer.writeln();
  buffer.writeln('- Status: ${tx.statusLabel}');
  buffer.writeln('- Product: ${tx.title}');
  buffer.writeln('- Description: ${tx.sub}');
  buffer.writeln('- Phone Number: ${tx.phone}');
  buffer.writeln('- Amount: ${tx.formattedAmount}');
  buffer.writeln('- Date: ${tx.date}');
  buffer.writeln('- Transaction Reference: ${tx.ref}');
  buffer.writeln();
  buffer.writeln('Thank you for using Data Naija.');
  return buffer.toString();
}

class _ReportSheet extends StatefulWidget {
  final Transaction tx;

  const _ReportSheet({required this.tx});

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  static const List<String> _reasons = [
    'Payment deducted, but data not received',
    'Transaction failed',
    'Transaction pending for too long',
    'Wrong phone number or recipient',
    'Incorrect data bundle or product',
    'Charged the wrong amount',
    'Other issue',
  ];

  String? _reason;
  final _infoCtrl = TextEditingController();
  bool _submitting = false;
  String? _reportRef;

  @override
  void dispose() {
    _infoCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_reason == null) return;
    setState(() => _submitting = true);
    // Simulated submission — the frontend-only build has no backend yet.
    // A production build must only show success when the backend confirms.
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _reportRef = 'RPT-${widget.tx.ref}';
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Text(
            'Report this transaction',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Transaction ${widget.tx.ref} · ${widget.tx.formattedAmount}',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: AppColors.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 14),
          ..._reasons.map((r) {
            final selected = _reason == r;
            return GestureDetector(
              onTap: () => setState(() => _reason = r),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                height: 48,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: selected ? AppColors.primary : AppColors.borderLight,
                    width: 1.5,
                  ),
                  color: selected ? const Color(0xFFF0FAF5) : Colors.white,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      r,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (selected)
                      const Icon(Icons.check, color: AppColors.primary, size: 20),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 14),
          TextField(
            controller: _infoCtrl,
            decoration: InputDecoration(
              hintText: 'Additional information (optional)',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.borderLight),
              ),
            ),
            maxLines: 2,
          ),
          const SizedBox(height: 18),
          DnPrimaryButton(
            label: _submitting ? 'Submitting...' : 'Submit Report',
            loading: _submitting,
            onPressed: (_reason == null || _submitting) ? null : _submit,
          ),
          if (_reportRef != null) ...[
            const SizedBox(height: 14),
            Text(
              'Report submitted. Reference: $_reportRef',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.successFg,
              ),
            ),
            const SizedBox(height: 12),
            DnOutlinedButton(
              label: 'Close',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ],
      ),
    );
  }
}
