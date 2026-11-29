// Item form rules (Figma item editor): sizes, photo limits and price.
// Run with: flutter test test/features/inventory

import 'package:flutter_test/flutter_test.dart';

import 'package:orange150_rental/features/inventory/models/item_form_rules.dart';
import 'package:orange150_rental/shared/models/item.dart';

void main() {
  test('item types are the Browse tabs; older types stay editable', () {
    expect(ItemFormRules.typeOptionsFor(ItemType.gown).map((o) => o.$2), [
      'Gowns',
      'Dress',
      'Suit',
    ]);
    expect(ItemFormRules.typeOptionsFor(ItemType.bearer).map((o) => o.$1), [
      ItemType.gown,
      ItemType.dress,
      ItemType.suit,
      ItemType.bearer,
    ]);
  });

  test('size list follows the age group; other sizes are custom', () {
    expect(ItemFormRules.sizesFor(AgeGroup.adult), contains('M'));
    expect(ItemFormRules.sizesFor(AgeGroup.kids), contains('6-8'));
    expect(ItemFormRules.isListedSize(' M ', AgeGroup.adult), isTrue);
    expect(ItemFormRules.isListedSize('M', AgeGroup.kids), isFalse);
    expect(ItemFormRules.isListedSize('40R', AgeGroup.adult), isFalse);
  });

  test('photos: JPG / PNG / WebP up to 750 KB', () {
    expect(ItemFormRules.photoProblem('a.JPG', 1000), isNull);
    expect(ItemFormRules.photoProblem('a.webp', 750 * 1024), isNull);
    expect(ItemFormRules.photoProblem('a.webp', 750 * 1024 + 1), isNotNull);
    expect(ItemFormRules.photoProblem('a.gif', 1000), isNotNull);
    expect(ItemFormRules.photoProblem('noext', 1000), isNotNull);
  });

  test('price must be above zero and at most 100,000', () {
    expect(ItemFormRules.priceError(''), 'Rental price is required.');
    expect(ItemFormRules.priceError('0'), isNotNull);
    expect(ItemFormRules.priceError('100001'), isNotNull);
    expect(ItemFormRules.priceError('2500.50'), isNull);
  });
}
