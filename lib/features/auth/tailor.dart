import 'package:equatable/equatable.dart';

/// A tailor shop (a partner). The account is created by the admin; the tailor
/// fills in the workshop details that riders and customers see.
class Tailor extends Equatable {
  const Tailor({
    required this.id,
    required this.shopName,
    required this.phone,
    this.ownerName = '',
    this.address = '',
    this.lat,
    this.lng,
    this.workshopPhotos = const [],
    this.opens = '',
    this.closes = '',
    this.about = '',
    this.rating,
    this.ratingCount = 0,
  });

  final String id;
  final String shopName;
  final String phone;
  final String ownerName;

  /// Written directions, Jordan-style ("next to the bakery").
  final String address;
  final double? lat;
  final double? lng;

  /// Photos of the shop front and inside, so riders and customers find it.
  final List<String> workshopPhotos;

  /// "09:00" / "21:00", empty when not set.
  final String opens;
  final String closes;
  final String about;

  /// Average of customer reviews (written by the customer app).
  final double? rating;
  final int ratingCount;

  bool get hasLocation => lat != null && lng != null;

  Tailor copyWith({
    String? shopName,
    String? ownerName,
    String? address,
    double? lat,
    double? lng,
    List<String>? workshopPhotos,
    String? opens,
    String? closes,
    String? about,
  }) =>
      Tailor(
        id: id,
        phone: phone,
        shopName: shopName ?? this.shopName,
        ownerName: ownerName ?? this.ownerName,
        address: address ?? this.address,
        lat: lat ?? this.lat,
        lng: lng ?? this.lng,
        workshopPhotos: workshopPhotos ?? this.workshopPhotos,
        opens: opens ?? this.opens,
        closes: closes ?? this.closes,
        about: about ?? this.about,
        rating: rating,
        ratingCount: ratingCount,
      );

  /// The fields the tailor may edit, as stored in Firestore.
  Map<String, Object?> profileFields() => {
        'shopName': shopName,
        'ownerName': ownerName,
        'address': address,
        'lat': lat,
        'lng': lng,
        'workshopPhotos': workshopPhotos,
        'opens': opens,
        'closes': closes,
        'about': about,
      };

  factory Tailor.fromMap(String id, Map<String, dynamic> d) => Tailor(
        id: id,
        shopName: d['shopName'] as String? ?? '',
        phone: d['phone'] as String? ?? '',
        ownerName: d['ownerName'] as String? ?? '',
        address: d['address'] as String? ?? '',
        lat: (d['lat'] as num?)?.toDouble(),
        lng: (d['lng'] as num?)?.toDouble(),
        workshopPhotos: (d['workshopPhotos'] as List?)?.cast<String>() ?? const [],
        opens: d['opens'] as String? ?? '',
        closes: d['closes'] as String? ?? '',
        about: d['about'] as String? ?? '',
        rating: (d['rating'] as num?)?.toDouble(),
        ratingCount: (d['ratingCount'] as num?)?.toInt() ?? 0,
      );

  @override
  List<Object?> get props => [
        id, shopName, phone, ownerName, address, lat, lng,
        workshopPhotos, opens, closes, about, rating, ratingCount,
      ];
}
