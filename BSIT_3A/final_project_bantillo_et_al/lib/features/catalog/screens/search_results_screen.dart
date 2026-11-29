// Search results (/browse/search/results?q=...), Figma "Search Results":
//   * a back arrow, the searched text in a red-bordered pill (tap it to
//     change the search) and a red "Filter" icon that opens the filter
//     sheet (type, age group, size, price, event date)
//   * grey dropdown chips for quick filters: Type, Size, Age and Price
//     (the design's Color / Material / Sleeve type need data the items do
//     not have, so the real filters are shown instead)
//   * the product grid (no hearts, as in the design)
//
// OWNER: Member 1.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:orange150_rental/core/router/route_names.dart';
import 'package:orange150_rental/core/theme/customer_colors.dart';
import 'package:orange150_rental/core/utils/error_messages.dart';
import 'package:orange150_rental/core/widgets/empty_view.dart';
import 'package:orange150_rental/core/widgets/error_view.dart';
import 'package:orange150_rental/features/catalog/models/catalog_rules.dart';
import 'package:orange150_rental/features/catalog/models/item_filter.dart';
import 'package:orange150_rental/features/catalog/services/catalog_service.dart';
import 'package:orange150_rental/features/catalog/widgets/filter_sheet.dart';
import 'package:orange150_rental/features/catalog/widgets/product_card.dart';
import 'package:orange150_rental/features/catalog/widgets/product_grid_skeleton.dart';
import 'package:orange150_rental/shared/models/item.dart';

/// Results for one search text.
class SearchResultsScreen extends StatefulWidget {
  /// Creates the screen for [query].
  const SearchResultsScreen({super.key, required this.query});

  /// The searched text.
  final String query;

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  final CatalogService _service = CatalogService();
  late ItemFilter _filter = ItemFilter(query: widget.query);
  late Future<(List<Item>, Map<String, int>)> _future = _load();
  List<String> _sizes = const [];

  @override
  void initState() {
    super.initState();
    _service.listSizes().then((s) {
      if (mounted) setState(() => _sizes = s);
    }, onError: (_) {});
  }

  /// Items for [_filter] and, without a date, the busy-day counts.
  Future<(List<Item>, Map<String, int>)> _load() async {
    final filter = _filter;
    final items = await _service.searchItems(filter);
    final busy = filter.eventDate == null
        ? await _service.busyDays().catchError((_) => <String, int>{})
        : const <String, int>{};
    return (items, busy);
  }

  void _apply(ItemFilter filter) => setState(() {
    _filter = filter;
    _future = _load();
  });

  Future<void> _openFilters() async {
    final result = await showFilterSheet(
      context,
      current: _filter,
      sizes: _sizes,
    );
    if (result != null) _apply(result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomerColors.page,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: Colors.white,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 8, 8, 8),
                child: Row(
                  children: [
                    const BackButton(),
                    Expanded(child: _queryPill()),
                    const SizedBox(width: 4),
                    _filterButton(),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 9),
          ColoredBox(
            color: Colors.white,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Row(children: _quickFilters()),
            ),
          ),
          Expanded(
            child: ColoredBox(color: Colors.white, child: _results()),
          ),
        ],
      ),
    );
  }

  /// The searched text; tapping it goes back to the search screen.
  Widget _queryPill() {
    return Semantics(
      button: true,
      label: 'Search: ${widget.query}. Change search',
      excludeSemantics: true,
      child: InkWell(
        onTap: () => context.pop(),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0xFFC10303)),
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1A000000),
                blurRadius: 3,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(Icons.search, size: 18, color: Colors.black),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  widget.query,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.black, fontSize: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Red filter icon with "Filter" under it and the active-filter count.
  Widget _filterButton() {
    final active = _filter.activeCount;
    return Tooltip(
      message: active == 0 ? 'Filters' : 'Filters ($active on)',
      child: InkWell(
        onTap: _openFilters,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Badge(
                isLabelVisible: active > 0,
                label: Text('$active'),
                child: const Icon(
                  Icons.filter_alt_outlined,
                  color: CustomerColors.brand,
                ),
              ),
              const Text(
                'Filter',
                style: TextStyle(color: CustomerColors.brand, fontSize: 10),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Type, Size, Age and Price dropdown chips.
  List<Widget> _quickFilters() {
    final price = PriceRange.of(_filter);
    return [
      _dropdown<ItemType>(
        label: 'Type',
        value: _filter.type?.tabLabel,
        options: [for (final t in ItemType.tabs) (t.tabLabel, t)],
        onSelected: (t) => _apply(
          t == null
              ? _filter.copyWith(clearType: true)
              : _filter.copyWith(type: t),
        ),
      ),
      _dropdown<String>(
        label: 'Size',
        value: _filter.size,
        options: [for (final s in _sizes) (s, s)],
        onSelected: (s) => _apply(
          s == null
              ? _filter.copyWith(clearSize: true)
              : _filter.copyWith(size: s),
        ),
      ),
      _dropdown<AgeGroup>(
        label: 'Age',
        value: _filter.ageGroup?.label,
        options: [for (final a in AgeGroup.values) (a.label, a)],
        onSelected: (a) => _apply(
          a == null
              ? _filter.copyWith(clearAgeGroup: true)
              : _filter.copyWith(ageGroup: a),
        ),
      ),
      _dropdown<PriceRange>(
        label: 'Price',
        value: price?.label,
        options: [for (final p in PriceRange.values) (p.label, p)],
        onSelected: (p) => _apply(
          p == null
              ? _filter.copyWith(clearPrice: true)
              : _filter
                    .copyWith(clearPrice: true)
                    .copyWith(minPrice: p.min, maxPrice: p.max),
        ),
      ),
    ];
  }

  /// One grey dropdown chip. Picking "Any" (null) clears that filter.
  Widget _dropdown<T>({
    required String label,
    required String? value,
    required List<(String, T)> options,
    required ValueChanged<T?> onSelected,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: PopupMenuButton<(T?,)>(
        tooltip: '$label filter',
        onSelected: (choice) => onSelected(choice.$1),
        itemBuilder: (_) => [
          PopupMenuItem(
            value: (null,),
            child: Text('Any ${label.toLowerCase()}'),
          ),
          for (final (text, v) in options)
            PopupMenuItem(value: (v,), child: Text(text)),
        ],
        child: Container(
          constraints: const BoxConstraints(minHeight: 32),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: value == null
                ? const Color(0x4AA59E9F)
                : CustomerColors.brand,
            borderRadius: BorderRadius.circular(3),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value ?? label,
                style: TextStyle(
                  color: value == null ? Colors.black : Colors.white,
                  fontSize: 12,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.keyboard_arrow_down,
                size: 16,
                color: value == null ? Colors.black : Colors.white,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Skeleton, error, empty or the grid.
  Widget _results() {
    return FutureBuilder<(List<Item>, Map<String, int>)>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const CustomScrollView(
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 24),
                sliver: ProductGridSkeleton(),
              ),
            ],
          );
        }
        if (snapshot.hasError) {
          return ErrorView(
            message: friendlyErrorMessage(
              snapshot.error!,
              fallback: 'Unable to load items. Please try again.',
            ),
            onRetry: () => _apply(_filter),
          );
        }
        final (items, busy) = snapshot.requireData;
        if (items.isEmpty) {
          return EmptyView(
            icon: Icons.search_off,
            message:
                'No items found for "${widget.query}". Try another word or '
                'fewer filters.',
            actionLabel: _filter.activeCount > 0 ? 'Clear filters' : null,
            onAction: _filter.activeCount > 0
                ? () => _apply(_filter.reset())
                : null,
          );
        }
        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              sliver: SliverLayoutBuilder(
                builder: (context, constraints) => SliverGrid.builder(
                  gridDelegate: productGridDelegate(
                    constraints.crossAxisExtent,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, i) => ProductCard(
                    item: items[i],
                    showFavorite: false,
                    onTap: () => context.pushNamed(
                      RouteNames.itemDetails,
                      pathParameters: {'itemId': items[i].id},
                    ),
                    tag: AvailabilityRules.tagFor(
                      searchedByDate: _filter.eventDate != null,
                      busyDays: busy[items[i].id] ?? 0,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
