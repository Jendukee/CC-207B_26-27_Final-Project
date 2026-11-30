// One booking in the staff bookings list. Display only; the screen decides
// what tapping does.
//
// Shop-side redesign (Phase 2): laid out like the customer's order card
// (My Bookings), so both sides read the same way (H4):
//
//   Ref O150-0012                          [Reserved]
//   ------------------------------------------------
//   [photo]  Ana Cruz
//            Ivory Ball Gown
//            Dec 9 – Dec 11, 2026 (event Dec 10)
//            Paid ₱875.00 · Balance ₱875.00
//            Penalty due ₱300.00      <- red, only when a return penalty
//                                        is still owed (0019)
//
// Figma "Bookings": blush card with a soft pink border and a round photo.
// The selected card (side panel on wide screens) gets a thicker maroon
// border, not only a color change (H1, accessibility).
//
// OWNER: Member 3.

import 'package:flutter/material.dart';

import 'package:orange150_rental/core/theme/app_colors.dart';
import 'package:orange150_rental/core/utils/formatters.dart';
import 'package:orange150_rental/core/widgets/status_chip.dart';
import 'package:orange150_rental/features/shop_bookings/models/booking_rules.dart';
import 'package:orange150_rental/features/shop_bookings/models/shop_booking.dart';
import 'package:orange150_rental/shared/models/booking_status.dart';

/// A card summarizing one booking.
class ShopBookingCard extends StatelessWidget {
  /// Creates the card. [selected] highlights it in the wide layout.
  const ShopBookingCard({
    super.key,
    required this.booking,
    required this.onTap,
    this.selected = false,
  });

  /// The booking to show.
  final ShopBooking booking;

  /// Called when the card is tapped.
  final VoidCallback onTap;

  /// True when this booking is open in the side panel.
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final row = booking.booking;
    final theme = Theme.of(context);
    final photo = booking.items.isEmpty ? null : booking.items.first.photoUrl;

    return Card(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      elevation: 0,
      color: const Color(0xFFFBF6F7),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: selected
            ? const BorderSide(color: AppColors.maroon, width: 2)
            : const BorderSide(color: Color(0xFFE2B9C1)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Semantics(
          selected: selected,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Ref ${row.referenceNo}',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    StatusChip.booking(BookingRules.effectiveStatus(row)),
                  ],
                ),
                const Divider(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipOval(
                      child: SizedBox.square(
                        dimension: 56,
                        child: photo == null
                            ? _noPhoto(theme)
                            : Image.network(
                                photo,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => _noPhoto(theme),
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            booking.customerName,
                            style: const TextStyle(
                              color: AppColors.inkDark,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (booking.items.isNotEmpty)
                            Text(
                              booking.itemNames,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          const SizedBox(height: 2),
                          Text(
                            '${Formatters.dateRange(row.pickupDate, row.returnDate)}'
                            ' (event ${Formatters.date(row.eventDate)})',
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Paid ${Formatters.peso(row.amountPaid)} · '
                            'Balance ${Formatters.peso(row.balance)}',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: row.balance > 0
                                  ? AppColors.deepRed
                                  : AppColors.textPrimary,
                            ),
                          ),
                          // Return penalties (0019): a small red label when
                          // a penalty is still owed (icon + text, H1).
                          if (row.hasPenaltyDue) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(
                                  Icons.report_outlined,
                                  size: 16,
                                  color: AppColors.deepRed,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    'Penalty due '
                                    '${Formatters.peso(row.penaltyDue)}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: AppColors.deepRed,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          // 0022: the customer sent a payment screenshot
                          // that staff have not recorded yet.
                          if (row.hasPaymentProof &&
                              row.status == BookingStatus.pending) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(
                                  Icons.receipt_long_outlined,
                                  size: 16,
                                  color: AppColors.success,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    'Payment screenshot sent',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: AppColors.success,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _noPhoto(ThemeData theme) => ColoredBox(
    color: const Color(0xFFD9D9D9),
    child: Icon(Icons.checkroom, color: theme.colorScheme.onSurfaceVariant),
  );
}
