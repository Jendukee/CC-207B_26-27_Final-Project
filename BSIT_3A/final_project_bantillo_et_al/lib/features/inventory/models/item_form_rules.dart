// Options and limits of the staff item form (Figma "ItemEditorModal").
//
// OWNER: Member 1.

import 'package:orange150_rental/shared/models/item.dart';

/// Size choices, photo limits and checks for the item form.
abstract final class ItemFormRules {
  /// Item type choices, named like the customer Browse tabs (Gowns, Dress,
  /// Suit; see ItemType.tabs).
  static final List<(ItemType, String)> typeOptions = [
    for (final t in ItemType.tabs) (t, t.tabLabel),
  ];

  /// [typeOptions], plus [current] when an older item uses a type that is
  /// no longer offered (Long gown, Bearer), so editing it keeps its type.
  static List<(ItemType, String)> typeOptionsFor(ItemType current) => [
    ...typeOptions,
    if (!typeOptions.any((o) => o.$1 == current)) (current, current.label),
  ];

  /// Sizes offered for adult items.
  static const List<String> adultSizes = [
    'XS',
    'S',
    'M',
    'L',
    'XL',
    'XXL',
    'Free size',
  ];

  /// Sizes offered for kids' items (age ranges).
  static const List<String> kidsSizes = [
    '2-4',
    '4-6',
    '6-8',
    '8-10',
    '10-12',
    '12-14',
  ];

  /// The size list for [group].
  static List<String> sizesFor(AgeGroup group) =>
      group == AgeGroup.kids ? kidsSizes : adultSizes;

  /// True when [size] is one of the listed sizes for [group]; other
  /// non-blank sizes are kept as a custom ("Other") size.
  static bool isListedSize(String size, AgeGroup group) =>
      sizesFor(group).contains(size.trim());

  /// Most photos an item can have.
  static const int maxPhotos = 6;

  /// Largest photo file allowed, in bytes (750 KB).
  static const int maxPhotoBytes = 750 * 1024;

  /// File types allowed.
  static const Set<String> photoExtensions = {'jpg', 'jpeg', 'png', 'webp'};

  /// Why the photo [fileName] of [bytes] bytes cannot be added, or null
  /// when it is fine.
  static String? photoProblem(String fileName, int bytes) {
    final dot = fileName.lastIndexOf('.');
    final ext = dot < 0 ? '' : fileName.substring(dot + 1).toLowerCase();
    if (!photoExtensions.contains(ext)) {
      return '$fileName is not a JPG, PNG or WebP photo.';
    }
    if (bytes > maxPhotoBytes) {
      return '$fileName is larger than 750 KB.';
    }
    return null;
  }

  /// Longest item name (same as the database check).
  static const int maxNameLength = 120;

  /// Highest rental price accepted.
  static const double maxPrice = 100000;

  /// Error for the price text, or null when valid.
  static String? priceError(String? text) {
    final value = double.tryParse((text ?? '').trim());
    if ((text ?? '').trim().isEmpty) return 'Rental price is required.';
    if (value == null || value <= 0) {
      return 'Enter a price greater than zero.';
    }
    if (value > maxPrice) return 'Enter a price up to ₱100,000.';
    return null;
  }
}
