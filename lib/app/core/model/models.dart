/// Plain data classes. Replace with your API models later.
library;

class ClothItem {
  final String id;
  final String name;
  final String iconAsset; // assets/icons/clothes/*.png
  final int pricePerPiece; // in rupees (SAMPLE)
  final String note;
  final String unit; // "piece" or "set" → "₹650 / set"
  final ClothQuestions questions; // asked when the customer adds this cloth
  final String? imageUrl; // API "image" (null = [iconAsset])

  const ClothItem({
    required this.id,
    required this.name,
    required this.iconAsset,
    required this.pricePerPiece,
    this.note = '',
    this.unit = 'piece',
    this.questions = const ClothQuestions(),
    this.imageUrl,
  });
}

/// Options shown on the "add cloth" sheet. Empty list = section not shown
/// (Pieces is only shown for multi-piece clothes; Fabric, Work and Issues always).
/// Every shown section is required; each has a "Don't know" option.
class ClothQuestions {
  static const dontKnow = 'Don\u2019t know';

  final List<String> pieces; // e.g. Lehenga, Choli, Dupatta (multi-select)
  final List<String> fabrics; // single select
  final List<String> work; // multi-select
  final List<String> issues; // multi-select

  const ClothQuestions({
    this.pieces = const [],
    this.fabrics = const [
      'Cotton',
      'Linen',
      'Silk',
      'Wool',
      'Polyester',
      'Other'
    ],
    this.work = const [
      'None',
      'Embroidery',
      'Print',
      'Sequins',
      'Beads',
      'Stone'
    ],
    this.issues = const [
      'No issues',
      'Stain',
      'Torn',
      'Colour fading',
      'Button / zip'
    ],
  });
}

/// The customer's answers for one piece they add.
class ClothDetails {
  final List<String> pieces;
  final String fabric;
  final List<String> work;
  final List<String> issues;
  final String note;
  final String? photoPath; // local file; TODO: upload with the order API

  const ClothDetails({
    this.pieces = const [],
    required this.fabric,
    this.work = const [],
    required this.issues,
    this.note = '',
    this.photoPath,
  });
}

/// A "What do you want cleaned?" category on Home (e.g. Sarees).
class ClothCategory {
  final String name; // Sarees
  final String iconAsset; // assets/icons/clothes/*.png
  final String unit; // one piece, used in "Prices are per saree"
  final List<String> itemIds; // ClothItem ids in a shop's price list
  final String? imageUrl; // API "image" (null = [iconAsset])

  const ClothCategory({
    required this.name,
    required this.iconAsset,
    required this.unit,
    required this.itemIds,
    this.imageUrl,
  });
}

class Shop {
  final String id;
  final String name;
  final String area;
  final double distanceKm;
  final double rating;
  final int ratingCount;
  final bool onApp; // false = "Not on app yet" (call only)
  final bool hasExpress;
  final String phone; // used for shops that are not on the app
  final String openTill; // hours, e.g. "9 am – 9 pm"
  final List<ClothItem> menu;
  final String? photo; // image URL (null = app's storefront picture)
  final String deliveryText; // "4–5 days"
  final bool verified;
  final int? startingPrice; // ₹ per piece, "From ₹60"
  final String city;
  final bool openForOrders;
  final bool freePickup;
  final bool isFavorite;

  const Shop({
    required this.id,
    required this.name,
    required this.area,
    required this.distanceKm,
    this.rating = 0,
    this.ratingCount = 0,
    this.onApp = true,
    this.hasExpress = false,
    this.phone = '',
    this.openTill = '',
    this.menu = const [],
    this.photo,
    this.deliveryText = '4–5 days',
    this.verified = true,
    this.startingPrice,
    this.city = '',
    this.openForOrders = true,
    this.freePickup = true,
    this.isFavorite = false,
  });
}

enum DeliverySpeed { standard, express }

enum PaymentMode { payNow, payAtDelivery }

/// Order steps, in the agreed order flow.
enum OrderStatus {
  waitingForShop('Waiting for shop'),
  newDateOffered('Shop offered a new date'),
  findingShop('Choose another shop'), // shop declined / no reply
  accepted('Request accepted'),
  pickedUp('Picked up by Porter'),
  atShop('Received at shop'),
  outForDelivery('Out for delivery'),
  delivered('Delivered');

  final String label;
  const OrderStatus(this.label);
}

class PickupSlot {
  final DateTime day;
  final String time; // 1-hour slot, e.g. "1–2 PM", or "Now"
  const PickupSlot(this.day, this.time);
}

class Order {
  final String id;
  final Shop shop;
  final Map<ClothItem, int> items;
  final Map<ClothItem, List<ClothDetails>> details; // answers per piece
  final PickupSlot pickup;
  final DeliverySpeed speed;
  final PaymentMode payment;
  final int itemTotal;
  final int expressFee;
  OrderStatus status;
  DateTime? offeredDate; // set when the shop offers a new date
  String? shopMessage;
  bool shopDeclined = false; // true: declined, false: did not reply in time
  final String pickupOtp;
  int? shopRating;
  int? deliveryRating;

  Order({
    required this.id,
    required this.shop,
    required this.items,
    this.details = const {},
    required this.pickup,
    required this.speed,
    required this.payment,
    required this.itemTotal,
    required this.expressFee,
    this.status = OrderStatus.waitingForShop,
    this.pickupOtp = '4719',
  });

  int get pieceCount => items.values.fold(0, (a, b) => a + b);
  int get total => itemTotal + expressFee; // pickup & delivery are free
  bool get isPaid => payment == PaymentMode.payNow;
}

/// Label shown on a saved address.
enum AddressType {
  home('Home'),
  work('Work'),
  other('Other');

  final String label;
  const AddressType(this.label);
}

/// A saved pickup / delivery address.
class Address {
  final String id;
  final AddressType type;
  final String flat; // required
  final String building;
  final String landmark;
  final String
      locality; // from the map pin, e.g. "Okhla Vihar, New Delhi 110025"
  final String contactName; // required
  final String mobile; // required, 10 digits
  final double distanceKm; // SAMPLE, from the current location
  final bool isDefault;
  final double? lat; // map pin (send to the save address API)
  final double? lng;
  // Parts of the map address (from the pin), sent to the API.
  final String area; // Okhla Vihar
  final String city; // New Delhi
  final String state; // Delhi
  final String pincode; // 110025

  const Address({
    required this.id,
    required this.type,
    required this.flat,
    this.building = '',
    this.landmark = '',
    required this.locality,
    required this.contactName,
    required this.mobile,
    this.distanceKm = 0,
    this.isDefault = false,
    this.lat,
    this.lng,
    this.area = '',
    this.city = '',
    this.state = '',
    this.pincode = '',
  });

  /// "Flat 12, 2nd floor, Green Residency, Okhla Vihar, New Delhi 110025 · near park gate"
  String get fullText {
    final parts = [flat, building, locality].where((s) => s.trim().isNotEmpty);
    final near =
        landmark.trim().isEmpty ? '' : ' · ${landmark.trim().toLowerCase()}';
    return '${parts.join(', ')}$near';
  }

  /// Body for POST /customer/addresses.
  Map<String, dynamic> toApiJson() => {
        'label': type.name, // home / work / other
        'contact_name': contactName,
        'contact_phone': mobile,
        'flat': flat,
        'building': building,
        'landmark': landmark,
        'map_address': locality,
        'area': area,
        'city': city,
        'state': state,
        'pincode': pincode,
        'lat': lat,
        'lng': lng,
        'is_default': isDefault,
      };

  /// Address from the API. [fallback] fills fields the response leaves out.
  factory Address.fromApiJson(Map json, {Address? fallback}) {
    String str(String key, String? or) {
      final v = json[key];
      return v == null ? (or ?? '') : v.toString();
    }

    double? dbl(String key, double? or) {
      final v = json[key];
      return v is num ? v.toDouble() : double.tryParse('$v') ?? or;
    }

    final label = str('label', fallback?.type.name).toLowerCase();
    return Address(
      id: str('id', fallback?.id),
      type: AddressType.values.firstWhere((t) => t.name == label,
          orElse: () => fallback?.type ?? AddressType.other),
      flat: str('flat', fallback?.flat),
      building: str('building', fallback?.building),
      landmark: str('landmark', fallback?.landmark),
      locality: str('map_address', fallback?.locality),
      contactName: str('contact_name', fallback?.contactName),
      mobile: str('contact_phone', fallback?.mobile),
      distanceKm: fallback?.distanceKm ?? 0,
      isDefault: json['is_default'] == null
          ? (fallback?.isDefault ?? false)
          : json['is_default'] == true ||
              json['is_default'] == 1 ||
              json['is_default'].toString() == 'true',
      lat: dbl('lat', fallback?.lat),
      lng: dbl('lng', fallback?.lng),
      area: str('area', fallback?.area),
      city: str('city', fallback?.city),
      state: str('state', fallback?.state),
      pincode: str('pincode', fallback?.pincode),
    );
  }

  Address copyWith({bool? isDefault}) => Address(
        id: id,
        type: type,
        flat: flat,
        building: building,
        landmark: landmark,
        locality: locality,
        contactName: contactName,
        mobile: mobile,
        distanceKm: distanceKm,
        isDefault: isDefault ?? this.isDefault,
        lat: lat,
        lng: lng,
        area: area,
        city: city,
        state: state,
        pincode: pincode,
      );
}

/// A place on the map: short name + full address line + map position.
class Place {
  final String name; // Okhla Vihar
  final String line; // Block B, Okhla Vihar, Jamia Nagar, New Delhi 110025
  final double? lat;
  final double? lng;
  final String area; // Okhla Vihar
  final String city; // New Delhi
  final String state; // Delhi
  final String pincode; // 110025
  const Place(this.name, this.line,
      {this.lat,
      this.lng,
      this.area = '',
      this.city = '',
      this.state = '',
      this.pincode = ''});
}
