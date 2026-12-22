// ALL DATA IN THIS FILE IS SAMPLE.
// Shop names, prices, ratings, fees and timings are placeholders until the
// team agrees pricing and payment rules. Replace with your backend.

import 'models.dart';

class Sample {
  /// Sample express charge (to be discussed with the team).
  static const int expressFee = 99;

  /// Sample time a shop has to reply before we show other shops.
  static const Duration shopReplyWindow = Duration(minutes: 1);

  static const String address = 'Flat 12, Okhla Vihar, New Delhi';

  // Profile (SAMPLE until the profile API is connected).
  static const String name = 'Aarav Sharma';
  static const String phone = '9876543210';
  static const String email = 'aarav.sharma@example.com';

  /// Shown for "Use my current location" (SAMPLE until GPS is added).
  static const String currentLocation =
      'Block B, Okhla Vihar, Jamia Nagar, New Delhi 110025';

  /// Places for the map pin and search (SAMPLE until a maps / places API is added).
  static const places = [
    Place('Okhla Vihar', currentLocation),
    Place('Jamia Nagar', 'Main Road, Jamia Nagar, New Delhi 110025'),
    Place('Batla House',
        'Gali No. 4, Batla House, Jamia Nagar, New Delhi 110025'),
    Place('Jasola', 'Tower B, Jasola District Centre, New Delhi 110025'),
    Place('Sukhdev Vihar', 'Pocket A, Sukhdev Vihar, New Delhi 110025'),
    Place('Abul Fazal Enclave', 'Part 1, Abul Fazal Enclave, New Delhi 110025'),
  ];

  static const addresses = [
    Address(
      id: 'a1',
      type: AddressType.home,
      flat: 'Flat 12, 2nd floor',
      building: 'Green Residency',
      landmark: 'Near park gate',
      locality: 'Okhla Vihar, New Delhi 110025',
      contactName: name,
      mobile: phone,
      distanceKm: 0.2,
      isDefault: true,
    ),
    Address(
      id: 'a2',
      type: AddressType.work,
      flat: 'Office 304, Tower B',
      locality: 'Jasola District Centre, New Delhi 110025',
      contactName: name,
      mobile: phone,
      distanceKm: 3.4,
    ),
  ];

  /// Past (delivered) orders shown on "My orders".
  static List<Order> pastOrders() => [
        Order(
          id: 'DC1031',
          shop: shops[1],
          items: {_kurta: 2, _saree: 2, _shirt: 2},
          pickup: PickupSlot(DateTime(2026, 12, 2), '10–11 AM'),
          speed: DeliverySpeed.standard,
          payment: PaymentMode.payNow,
          itemTotal: 980,
          expressFee: 0,
          status: OrderStatus.delivered,
        )..shopRating = 5,
        Order(
          id: 'DC1019',
          shop: shops[0],
          items: {_saree: 1, _shirt: 1},
          pickup: PickupSlot(DateTime(2026, 11, 24), '5–6 PM'),
          speed: DeliverySpeed.standard,
          payment: PaymentMode.payAtDelivery,
          itemTotal: 380,
          expressFee: 0,
          status: OrderStatus.delivered,
        ),
      ];

  static const categories = [
    ClothCategory(
        name: 'Shirts',
        iconAsset: 'assets/icons/clothes/shirt.png',
        unit: 'shirt',
        itemIds: ['shirt']),
    ClothCategory(
        name: 'Suits',
        iconAsset: 'assets/icons/clothes/suit.png',
        unit: 'suit',
        itemIds: ['suit']),
    ClothCategory(
        name: 'Sarees',
        iconAsset: 'assets/icons/clothes/saree.png',
        unit: 'saree',
        itemIds: ['saree', 'saree_silk']),
    ClothCategory(
        name: 'Lehenga',
        iconAsset: 'assets/icons/clothes/lehenga.png',
        unit: 'lehenga',
        itemIds: ['lehenga']),
    ClothCategory(
        name: 'Jackets',
        iconAsset: 'assets/icons/clothes/jacket.png',
        unit: 'jacket',
        itemIds: ['jacket']),
    ClothCategory(
        name: 'Trousers',
        iconAsset: 'assets/icons/clothes/trousers.png',
        unit: 'trouser',
        itemIds: ['trousers']),
    ClothCategory(
        name: 'Kurtas',
        iconAsset: 'assets/icons/clothes/kurta.png',
        unit: 'kurta',
        itemIds: ['kurta']),
    ClothCategory(
        name: 'Blankets',
        iconAsset: 'assets/icons/clothes/blanket.png',
        unit: 'blanket',
        itemIds: ['blanket']),
    ClothCategory(
        name: 'Curtains',
        iconAsset: 'assets/icons/clothes/curtains.png',
        unit: 'panel',
        itemIds: ['curtains']),
  ];

  /// Area name shown under page titles ("Shops near Okhla Vihar").
  static const String area = 'Okhla Vihar';

  // Questions asked on the "add cloth" sheet (SAMPLE option lists).
  static const _ethnicFabrics = [
    'Silk',
    'Velvet',
    'Net',
    'Georgette',
    'Chiffon',
    'Brocade',
    'Cotton',
    'Other',
  ];
  static const _work = [
    'None',
    'Stone',
    'Sequins',
    'Zari / Zardozi',
    'Mirror',
    'Embroidery',
    'Gota patti',
    'Beads',
  ];
  static const _ethnicIssues = [
    'No issues',
    'Stain',
    'Torn',
    'Loose stones',
    'Colour fading',
    'Zip / hook',
  ];
  static const _suitQ = ClothQuestions(
    pieces: ['Coat', 'Trousers', 'Waistcoat'],
    fabrics: ['Wool', 'Linen', 'Cotton', 'Polyester', 'Velvet', 'Other'],
  );
  static const _sareeQ = ClothQuestions(
    pieces: ['Saree', 'Blouse', 'Petticoat'],
    fabrics: _ethnicFabrics,
    work: _work,
    issues: _ethnicIssues,
  );
  static const _lehengaQ = ClothQuestions(
    pieces: ['Lehenga', 'Choli', 'Dupatta', 'Can-can'],
    fabrics: _ethnicFabrics,
    work: _work,
    issues: _ethnicIssues,
  );
  static const _kurtaQ = ClothQuestions(
    pieces: ['Kurta', 'Pyjama', 'Dupatta'],
    fabrics: _ethnicFabrics,
    work: _work,
    issues: _ethnicIssues,
  );
  static const _homeQ = ClothQuestions(
    fabrics: ['Cotton', 'Wool', 'Silk', 'Velvet', 'Polyester', 'Other'],
  );

  static const _shirt = ClothItem(
      id: 'shirt',
      name: 'Shirt',
      category: 'Men',
      iconAsset: 'assets/icons/clothes/shirt.png',
      pricePerPiece: 60,
      note: 'Cotton, linen or silk');
  static const _trousers = ClothItem(
      id: 'trousers',
      name: 'Trousers',
      category: 'Men',
      iconAsset: 'assets/icons/clothes/trousers.png',
      pricePerPiece: 70,
      note: 'Formal or casual');
  static const _suit = ClothItem(
      id: 'suit',
      name: 'Suit (2-piece)',
      category: 'Men',
      iconAsset: 'assets/icons/clothes/suit.png',
      pricePerPiece: 320,
      note: 'Coat and trousers',
      questions: _suitQ);
  static const _jacket = ClothItem(
      id: 'jacket',
      name: 'Jacket',
      category: 'Men',
      iconAsset: 'assets/icons/clothes/jacket.png',
      pricePerPiece: 250);
  static const _saree = ClothItem(
      id: 'saree',
      name: 'Saree (plain)',
      category: 'Women',
      iconAsset: 'assets/icons/clothes/saree.png',
      pricePerPiece: 150,
      note: 'Cotton, georgette or chiffon',
      questions: _sareeQ);
  static const _sareeSilk = ClothItem(
      id: 'saree_silk',
      name: 'Saree (silk / heavy work)',
      category: 'Women',
      iconAsset: 'assets/icons/clothes/saree.png',
      pricePerPiece: 250,
      note: 'Banarasi, Kanjeevaram, zari',
      questions: _sareeQ);
  static const _lehenga = ClothItem(
      id: 'lehenga',
      name: 'Lehenga (heavy work)',
      category: 'Ethnic wear',
      iconAsset: 'assets/icons/clothes/lehenga.png',
      pricePerPiece: 650,
      note: 'Price per set',
      unit: 'set',
      questions: _lehengaQ);
  static const _kurta = ClothItem(
      id: 'kurta',
      name: 'Kurta',
      category: 'Ethnic wear',
      iconAsset: 'assets/icons/clothes/kurta.png',
      pricePerPiece: 90,
      questions: _kurtaQ);
  static const _blanket = ClothItem(
      id: 'blanket',
      name: 'Blanket',
      category: 'Home items',
      iconAsset: 'assets/icons/clothes/blanket.png',
      pricePerPiece: 300,
      questions: _homeQ);
  static const _curtains = ClothItem(
      id: 'curtains',
      name: 'Curtains (per panel)',
      category: 'Home items',
      iconAsset: 'assets/icons/clothes/curtains.png',
      pricePerPiece: 180,
      questions: _homeQ);

  static const _fullMenu = [
    _shirt,
    _trousers,
    _suit,
    _jacket,
    _saree,
    _sareeSilk,
    _lehenga,
    _kurta,
    _blanket,
    _curtains,
  ];

  static const shops = [
    Shop(
      id: 's1',
      name: 'Shree Dry Cleaners',
      area: 'Okhla Vihar',
      distanceKm: 1.2,
      rating: 4.7,
      ratingCount: 212,
      hasExpress: true,
      openTill: '9 pm',
      menu: _fullMenu,
    ),
    Shop(
      id: 's2',
      name: 'Royal Fabric Care',
      area: 'Jamia Nagar',
      distanceKm: 2.3,
      rating: 4.5,
      ratingCount: 168,
      hasExpress: true,
      openTill: '8 pm',
      menu: _fullMenu,
    ),
    Shop(
      id: 's3',
      name: 'Sparkle Dry Clean',
      area: 'Batla House',
      distanceKm: 3.1,
      rating: 4.4,
      ratingCount: 96,
      openTill: '8:30 pm',
      menu: _fullMenu,
    ),
  ];
}
