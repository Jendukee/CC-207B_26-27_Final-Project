// Unit tests for the Browse rules (customer redesign, Phase 1): category
// toggles, price ranges, availability tags and the filter badge count.
// Run with: flutter test test/features/catalog

import 'package:flutter_test/flutter_test.dart';

import 'package:orange150_rental/features/catalog/models/catalog_rules.dart';
import 'package:orange150_rental/features/catalog/models/item_filter.dart';
import 'package:orange150_rental/shared/models/item.dart';

void main() {
  group('BrowseCategory', () {
    test('each tab filters on its own criterion only', () {
      expect(BrowseCategory.gowns.filter.types, {
        ItemType.gown,
        ItemType.longGown,
      });
      expect(BrowseCategory.dress.filter.types, {ItemType.dress});
      expect(BrowseCategory.suit.filter.types, {
        ItemType.suit,
        ItemType.bearer,
      });
      expect(BrowseCategory.kids.filter.ageGroup, AgeGroup.kids);
      expect(BrowseCategory.kids.filter.types, isNull);
    });
  });

  group('ItemFilter.matches', () {
    const bearer = Item(
      id: 'b',
      name: 'Ring Bearer Set',
      type: ItemType.bearer,
      ageGroup: AgeGroup.kids,
      size: '6',
      price: 900,
    );
    test('Suit tab includes bearer outfits', () {
      expect(BrowseCategory.suit.filter.matches(bearer), isTrue);
      expect(BrowseCategory.dress.filter.matches(bearer), isFalse);
    });
    test('a type filter covers its group (Suit = suit + bearer)', () {
      expect(const ItemFilter(type: ItemType.suit).matches(bearer), isTrue);
      expect(const ItemFilter(type: ItemType.gown).matches(bearer), isFalse);
      expect(ItemType.longGown.tab, ItemType.gown);
      expect(ItemType.tabs.map((t) => t.tabLabel), ['Gowns', 'Dress', 'Suit']);
    });

    test('query, size and price', () {
      expect(const ItemFilter(query: 'bearer').matches(bearer), isTrue);
      expect(const ItemFilter(query: 'gown').matches(bearer), isFalse);
      expect(const ItemFilter(size: '6').matches(bearer), isTrue);
      expect(const ItemFilter(maxPrice: 800).matches(bearer), isFalse);
    });
  });

  group('PriceRange', () {
    test('of() finds the chip matching the filter prices', () {
      final filter = const ItemFilter().copyWith(
        minPrice: 1500,
        maxPrice: 3000,
      );
      expect(PriceRange.of(filter), PriceRange.from1500To3000);
      expect(PriceRange.of(const ItemFilter()), isNull);
    });

    test('open-ended ranges', () {
      final over = const ItemFilter().copyWith(minPrice: 5000.01);
      expect(PriceRange.of(over), PriceRange.over5000);
    });
  });

  group('AvailabilityRules.tagFor', () {
    test('date search results are available on that date', () {
      expect(
        AvailabilityRules.tagFor(searchedByDate: true, busyDays: 0),
        AvailabilityTag.availableOnYourDate,
      );
    });

    test('few dates left from 15 busy days in the next 30', () {
      expect(
        AvailabilityRules.tagFor(searchedByDate: false, busyDays: 15),
        AvailabilityTag.fewDatesLeft,
      );
      expect(
        AvailabilityRules.tagFor(searchedByDate: false, busyDays: 14),
        isNull,
      );
    });
  });

  test('activeCount and reset', () {
    final filter = const ItemFilter(
      query: 'ivory',
    ).copyWith(type: ItemType.gown, size: 'M', minPrice: 1500, maxPrice: 3000);
    expect(filter.activeCount, 3); // type, size, price (search not counted)
    final reset = filter.reset();
    expect(reset.activeCount, 0);
    expect(reset.query, 'ivory');
  });
}
