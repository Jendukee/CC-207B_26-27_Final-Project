// Payment screenshot widgets (0022):
//   * PaymentProofUpload (customer): on "Request submitted" and on a
//     pending booking's details. Upload, or replace, the GCash / bank
//     screenshot. Big photos are compressed to 3 MB.
//   * PaymentProofImage (customer and staff): the screenshot, tap to
//     open it full size.
// Sending a screenshot does not mark the booking paid: staff check it and
// use Record payment.
//
// OWNER: Member 2 (my_bookings).

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:orange150_rental/core/services/payment_proof_service.dart';
import 'package:orange150_rental/core/utils/error_messages.dart';
import 'package:orange150_rental/core/utils/formatters.dart';
import 'package:orange150_rental/features/inventory/services/photo_compressor.dart';
import 'package:orange150_rental/shared/models/booking.dart';

/// Upload / replace the payment screenshot of a pending [booking].
class PaymentProofUpload extends StatefulWidget {
  /// Creates the section.
  const PaymentProofUpload({super.key, required this.booking});

  /// The pending booking.
  final Booking booking;

  @override
  State<PaymentProofUpload> createState() => _PaymentProofUploadState();
}

class _PaymentProofUploadState extends State<PaymentProofUpload> {
  final PaymentProofService _service = PaymentProofService();
  late Booking _booking = widget.booking;
  bool _busy = false;

  Future<void> _pick() async {
    final messenger = ScaffoldMessenger.of(context);
    final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (file == null) return;
    setState(() => _busy = true);
    try {
      final prepared = PhotoCompressor.prepare(
        await file.readAsBytes(),
        maxBytes: PaymentProofService.maxBytes,
      );
      if (prepared == null) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Use a JPG, PNG or WebP screenshot.')),
        );
        return;
      }
      final updated = await _service.upload(
        booking: _booking,
        bytes: prepared.bytes,
        extension: prepared.extension,
      );
      if (!mounted) return;
      setState(() => _booking = updated);
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Screenshot sent. The shop will confirm your payment.'),
        ),
      );
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            friendlyErrorMessage(
              error,
              fallback: 'Could not send the screenshot. Please try again.',
            ),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sentAt = _booking.paymentProofAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _booking.hasPaymentProof
              ? 'Screenshot sent${sentAt == null ? '' : ' ${Formatters.dateTime(sentAt.toLocal())}'}. '
                    'The shop will confirm your payment.'
              : 'After paying, upload a screenshot of the transaction so the '
                    'shop can confirm it faster.',
        ),
        if (_booking.hasPaymentProof) ...[
          const SizedBox(height: 8),
          PaymentProofImage(path: _booking.paymentProofPath!),
        ],
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _busy ? null : _pick,
          icon: _busy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.upload_file),
          label: Text(
            _booking.hasPaymentProof
                ? 'Replace screenshot'
                : 'Upload payment screenshot',
          ),
        ),
      ],
    );
  }
}

/// The screenshot at [path]; tap to see it full size.
class PaymentProofImage extends StatefulWidget {
  /// Creates the image.
  const PaymentProofImage({super.key, required this.path, this.height = 180});

  /// Storage path in the payment-proofs bucket.
  final String path;

  /// Thumbnail height.
  final double height;

  @override
  State<PaymentProofImage> createState() => _PaymentProofImageState();
}

class _PaymentProofImageState extends State<PaymentProofImage> {
  late Future<String> _url = PaymentProofService().viewUrl(widget.path);

  @override
  void didUpdateWidget(PaymentProofImage old) {
    super.didUpdateWidget(old);
    if (old.path != widget.path) {
      _url = PaymentProofService().viewUrl(widget.path);
    }
  }

  void _open(String url) => showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      insetPadding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: InteractiveViewer(
              child: Image.network(url, semanticLabel: 'Payment screenshot'),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _url,
      builder: (context, snapshot) {
        final url = snapshot.data;
        if (snapshot.hasError) {
          return const Text('Could not load the screenshot.');
        }
        if (url == null) {
          return SizedBox(
            height: widget.height,
            child: const Center(child: CircularProgressIndicator()),
          );
        }
        return Align(
          alignment: Alignment.centerLeft,
          child: Semantics(
            button: true,
            label: 'Open payment screenshot',
            child: InkWell(
              onTap: () => _open(url),
              borderRadius: BorderRadius.circular(8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  url,
                  height: widget.height,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) =>
                      const Text('Could not load the screenshot.'),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
