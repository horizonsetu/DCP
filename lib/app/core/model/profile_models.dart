/// GET /customer/profile.
/// {"id": 2, "name": "...", "phone": "...", "email": null, "avatar": null,
///  "stats": {"orders_done": 0, "saved_addresses": 1, "ratings_given": 0}}
/// Missing text → '', missing numbers → 0.
class CustomerProfile {
  const CustomerProfile({
    this.id = 0,
    this.name = '',
    this.phone = '',
    this.email = '',
    this.avatar,
    this.ordersDone = 0,
    this.savedAddresses = 0,
    this.ratingsGiven = 0,
  });

  final int id;
  final String name;
  final String phone;
  final String email;
  final String? avatar; // picture URL (null = initial letter)
  final int ordersDone;
  final int savedAddresses;
  final int ratingsGiven;

  factory CustomerProfile.fromJson(Map json) {
    final stats = json['stats'] is Map ? json['stats'] as Map : const {};
    String str(dynamic v) => v == null ? '' : v.toString().trim();
    int count(dynamic v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;
    final avatar = str(json['avatar']);
    return CustomerProfile(
      id: count(json['id']),
      name: str(json['name']),
      phone: str(json['phone']),
      email: str(json['email']),
      avatar: avatar.isEmpty ? null : avatar,
      ordersDone: count(stats['orders_done']),
      savedAddresses: count(stats['saved_addresses']),
      ratingsGiven: count(stats['ratings_given']),
    );
  }

  /// PUT /customer/profile answers without "stats": keep the ones we have.
  CustomerProfile withStatsOf(CustomerProfile? old) => old == null
      ? this
      : CustomerProfile(
          id: id,
          name: name,
          phone: phone,
          email: email,
          avatar: avatar,
          ordersDone: old.ordersDone,
          savedAddresses: old.savedAddresses,
          ratingsGiven: old.ratingsGiven,
        );

  CustomerProfile copyWith({String? name, String? email}) => CustomerProfile(
        id: id,
        name: name ?? this.name,
        phone: phone,
        email: email ?? this.email,
        avatar: avatar,
        ordersDone: ordersDone,
        savedAddresses: savedAddresses,
        ratingsGiven: ratingsGiven,
      );
}
