import 'models.dart';

/// Home banner from GET /customer/home: {"key", "image", "updated_at"}.
class HomeBanner {
  const HomeBanner({required this.key, required this.image});
  final String key;
  final String image; // full URL

  factory HomeBanner.fromJson(Map json) => HomeBanner(
        key: (json['key'] ?? '').toString(),
        image: (json['image'] ?? '').toString(),
      );
}

/// GET /customer/home.
class HomeData {
  const HomeData({
    this.defaultAddress,
    String? addressLine,
    this.addressesCount = 0,
    this.banners = const [],
    this.categories = const [],
    this.shops = const [],
    this.shopCount = 0,
  }) : _addressLine = addressLine;

  /// Shown in the Home header; null = the customer has no address yet.
  final Address? defaultAddress;

  /// The server's one-line address ("full_text").
  String get addressLine => _addressLine ?? defaultAddress?.fullText ?? '';
  final String? _addressLine;

  final int addressesCount;
  final List<HomeBanner> banners;
  final List<ClothCategory> categories;
  final List<Shop> shops;
  final int shopCount;

  factory HomeData.fromJson(Map json) {
    final categories = [
      for (final c in _list(json['categories']))
        if (c is Map) HomeCloth.category(c),
    ];
    final shopsJson = json['shops'];
    final shops = [
      for (final s in _list(shopsJson is Map ? shopsJson['data'] : shopsJson))
        if (s is Map) HomeCloth.shop(s, categories),
    ];
    final a = json['default_address'];
    final line = a is Map ? a['full_text']?.toString().trim() : null;
    return HomeData(
      defaultAddress: a is Map ? Address.fromApiJson(a) : null,
      addressLine: (line == null || line.isEmpty) ? null : line,
      addressesCount: _int(json['addresses_count']) ?? 0,
      banners: [
        for (final b in _list(json['banners']))
          if (b is Map && (b['image'] ?? '').toString().isNotEmpty)
            HomeBanner.fromJson(b),
      ],
      categories: categories,
      shops: shops,
      shopCount:
          (shopsJson is Map ? _int(shopsJson['count']) : null) ?? shops.length,
    );
  }

  static List _list(dynamic v) => v is List ? v : const [];
  static int? _int(dynamic v) => v is num ? v.toInt() : int.tryParse('$v');
}

/// Turns the API's cloth types and shops into the app's models.
class HomeCloth {
  HomeCloth._();

  /// API cloth type {"id": 1, "name": "Shirt", "image": url, ...} →
  /// category with one item. The picture is "image" (not "icon"); when it is
  /// null no picture is shown.
  static ClothCategory category(Map json) {
    final name = (json['name'] ?? '').toString();
    final image = json['image']?.toString();
    return ClothCategory(
      name: name,
      iconAsset: '', // no local icon: only the API picture
      imageUrl: (image == null || image.isEmpty) ? null : image,
      unit: unitFor(name),
      itemIds: [itemId(json['id'], name)],
    );
  }

  /// Shop from the API. Its "categories" (cloth type names) become the price
  /// list; the API has no prices yet, so each one is ₹0.
  static Shop shop(Map json, List<ClothCategory> categories) {
    String str(String key) => (json[key] ?? '').toString();
    double dbl(String key) {
      final v = json[key];
      return v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
    }

    bool flag(String key) =>
        json[key] == true || json[key] == 1 || json[key].toString() == 'true';

    final names = [
      for (final c in (json['categories'] is List ? json['categories'] : []))
        c.toString()
    ];
    final photo = json['photo']?.toString();
    final price = json['starting_price'] ?? json['from_price'];
    return Shop(
      id: str('id'),
      name: str('name'),
      area: str('area'),
      city: str('city'),
      distanceKm: dbl('distance_km'),
      rating: dbl('rating'), // null = no ratings yet → 0
      ratingCount: (json['rating_count'] as num?)?.toInt() ?? 0,
      onApp: flag('on_app'),
      hasExpress: flag('express'),
      phone: str('phone'),
      openTill: str('hours'),
      photo: (photo == null || photo.isEmpty) ? null : photo,
      deliveryText: str('delivery_text'), // empty = not shown
      verified: flag('verified'),
      startingPrice: price is num ? price.toInt() : null,
      openForOrders: flag('open_for_orders'),
      freePickup: flag('free_pickup'),
      isFavorite: flag('is_favorite'),
      menu: [
        for (final n in names)
          _item(n, categories.where((c) => c.name == n).firstOrNull),
      ],
    );
  }

  /// Price list item for cloth type [n] ([type]: the matching cloth type,
  /// for its id and picture).
  static ClothItem _item(String n, ClothCategory? type) => ClothItem(
        id: type?.itemIds.first ?? itemId(null, n),
        name: n,
        iconAsset: '', // no local icon: only the API picture
        imageUrl: type?.imageUrl,
        pricePerPiece: 0, // TODO: price per cloth type from the API
        unit: n.contains('-piece') ? 'set' : 'piece', // "Suit (2-piece)"
      );

  /// Same id for a cloth type in the category list and in a shop's menu.
  static String itemId(dynamic id, String name) =>
      id == null ? 'cloth_${name.toLowerCase()}' : 'cloth_$id';

  /// "Prices are per …": "Curtain (per panel)" → panel, "Saree (plain)" → saree.
  static String unitFor(String name) {
    final per = RegExp(r'per (\w+)').firstMatch(name.toLowerCase());
    if (per != null) return per.group(1)!;
    return name.split('(').first.trim().toLowerCase();
  }
}
