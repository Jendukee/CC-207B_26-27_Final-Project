// "Reserve Now" bottom sheet (customer redesign, Phase 1), like the
// variation picker of a shopping app: pick the EVENT date on an
// availability calendar (unavailable dates blocked), see the 3-day rental
// window (pick-up, event, return), then press Continue. Styled like the
// Figma "Book Now" step 1 ("Reserve your outfit" / "When is your event?").
//
// Usage:
//   final date = await showReserveDateSheet(context, ...);
//   if (date != null) // open checkout for that date
//
// OWNER: Member 1.

import 'package:flutter/material.dart';

import 'package:orange150_rental/core/utils/formatters.dart';
import 'package:orange150_rental/core/widgets/sticky_action_bar.dart';
import 'package:orange150_rental/features/catalog/widgets/availability_calendar.dart';
import 'package:orange150_rental/shared/models/item.dart';

/// Opens the sheet; returns the chosen event date, or null if closed.
Future<DateTime?> showReserveDateSheet(
  BuildContext context, {
  required Item item,
  required Set<DateTime> blockedDays,
  required DateTime earliest,
  required DateTime latest,
  DateTime? initial,
}) {
  return showModalBottomSheet<DateTime>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    // Figma: 18 px rounded top, header with a close X instead of a handle.
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    builder: (_) => _ReserveDateSheet(
      item: item,
      blockedDays: blockedDays,
      earliest: earliest,
      latest: latest,
      initial: initial,
    ),
  );
}

class _ReserveDateSheet extends StatefulWidget {
  const _ReserveDateSheet({
    required this.item,
    required this.blockedDays,
    required this.earliest,
    required this.latest,
    this.initial,
  });

  final Item item;
  final Set<DateTime> blockedDays;
  final DateTime earliest;
  final DateTime latest;
  final DateTime? initial;

  @override
  State<_ReserveDateSheet> createState() => _ReserveDateSheetState();
}

class _ReserveDateSheetState extends State<_ReserveDateSheet> {
  late DateTime? _event = widget.initial;

  @override
  Widget build(BuildContext context) {
    final event = _event;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.92,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Figma header: orange eyebrow, item name and a close X.
          Container(
            padding: const EdgeInsets.fromLTRB(18, 16, 8, 16),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xFFEDE7DF))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'RESERVE YOUR OUTFIT',
                        style: TextStyle(
                          color: Color(0xFFB0561F),
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.98,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${widget.item.name} · Size ${widget.item.size}',
                        style: const TextStyle(
                          color: _titleColor,
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'When is your event?',
                  style: TextStyle(
                    color: _titleColor,
                    fontSize: 25,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Rental is 3 days: pick-up the day before, the event, and '
                  'return the day after. Booked dates are struck through.',
                  style: TextStyle(color: _mutedColor, fontSize: 13),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Event date',
                  style: TextStyle(
                    color: Color(0xFF4D4445),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 7),
                AvailabilityCalendar(
                  blockedDays: widget.blockedDays,
                  earliest: widget.earliest,
                  latest: widget.latest,
                  selected: event,
                  onSelect: (date) => setState(() => _event = date),
                ),
                const SizedBox(height: 18),
                // The 3-day window: pick-up, event (dark), return.
                Row(
                  children: [
                    _windowDay(
                      1,
                      'Pick-up',
                      event?.subtract(const Duration(days: 1)),
                      'Day 1',
                    ),
                    const SizedBox(width: 5),
                    _windowDay(2, 'Event', event, 'Your special day'),
                    const SizedBox(width: 5),
                    _windowDay(
                      3,
                      'Return',
                      event?.add(const Duration(days: 1)),
                      'Day 3',
                    ),
                  ],
                ),
              ],
            ),
          ),
          StickyActionBar(
            message: event == null ? 'Tap a free date to continue.' : null,
            action: FilledButton(
              onPressed: event == null
                  ? null
                  : () => Navigator.of(context).pop(event),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF751C2D),
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
                textStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text('Continue'),
            ),
          ),
        ],
      ),
    );
  }

  /// One tile of the 3-day window; the event day is black.
  Widget _windowDay(int number, String label, DateTime? date, String note) {
    final dark = number == 2;
    final soft = dark ? const Color(0xFFD9EFED) : const Color(0xFF6F6466);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 13),
        decoration: BoxDecoration(
          color: dark ? Colors.black : const Color(0xFFF7F3ED),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Container(
              width: 25,
              height: 25,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Color(0xFFF39A5A),
                shape: BoxShape.circle,
              ),
              child: Text(
                '$number',
                style: const TextStyle(
                  color: Color(0xFF492507),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label.toUpperCase(),
              style: TextStyle(color: soft, fontSize: 10, letterSpacing: 0.9),
            ),
            const SizedBox(height: 4),
            Text(
              date == null ? '—' : Formatters.date(date),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: dark ? Colors.white : const Color(0xFF263130),
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              note,
              textAlign: TextAlign.center,
              style: TextStyle(color: soft, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}

// Figma reservation sheet colors.
const Color _titleColor = Color(0xFF173432);
const Color _mutedColor = Color(0xFF746B6C);
