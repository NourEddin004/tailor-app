import 'package:equatable/equatable.dart';

/// A tailor shop (a partner). Created by the admin, not by the tailor.
class Tailor extends Equatable {
  const Tailor({required this.id, required this.shopName, required this.phone});

  final String id;
  final String shopName;
  final String phone;

  @override
  List<Object?> get props => [id, shopName, phone];
}
