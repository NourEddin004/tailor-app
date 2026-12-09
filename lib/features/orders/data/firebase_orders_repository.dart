import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/config.dart';
import '../../../core/order_code.dart';
import '../../auth/tailor.dart';
import 'order.dart';
import 'orders_repository.dart';
import 'photo_uploader.dart';

class FirebaseOrdersRepository implements OrdersRepository {
  FirebaseOrdersRepository(this._db, this._photos);

  final FirebaseFirestore _db;
  final PhotoUploader _photos;

  CollectionReference<Map<String, dynamic>> get _orders =>
      _db.collection(AppConfig.orders);

  @override
  Stream<List<TailorOrder>> watchOrders(Tailor tailor) => _orders
      .where('tailorId', isEqualTo: tailor.id)
      .orderBy('createdAt', descending: true)
      .limit(300)
      .snapshots()
      .map((s) => s.docs.map(_fromDoc).toList());

  @override
  Future<TailorOrder> create(Tailor tailor, OrderDraft draft) async {
    final photoUrl = draft.photoBytes == null
        ? null
        : await _photos.upload(Uint8List.fromList(draft.photoBytes!));

    // Pick a free 6-digit number. A clash is very unlikely; the transaction
    // makes sure two orders never get the same one.
    for (var attempt = 0; attempt < 5; attempt++) {
      final code = OrderCode.generate();
      final orderRef = _orders.doc(code);
      final trackRef = _db.collection(AppConfig.tracking).doc(code);
      final created = await _db.runTransaction<bool>((tx) async {
        if ((await tx.get(trackRef)).exists) return false;
        final now = FieldValue.serverTimestamp();
        tx
          ..set(orderRef, {
            'code': code,
            'tailorId': tailor.id,
            'shopName': tailor.shopName,
            'customerName': draft.customerName,
            'customerPhone': draft.customerPhone,
            'photoUrl': photoUrl,
            'notes': draft.notes,
            'status': OrderStatus.received.name,
            'dueDate': draft.dueDate == null ? null : Timestamp.fromDate(draft.dueDate!),
            'price': draft.price,
            'createdAt': now,
            'updatedAt': now,
          })
          ..set(trackRef, {
            'shopName': tailor.shopName,
            'status': OrderStatus.received.name,
            'updatedAt': now,
          });
        return true;
      });
      if (created) {
        return TailorOrder(
          code: code,
          tailorId: tailor.id,
          shopName: tailor.shopName,
          customerName: draft.customerName,
          customerPhone: draft.customerPhone,
          photoUrl: photoUrl,
          notes: draft.notes,
          status: OrderStatus.received,
          createdAt: DateTime.now(),
          dueDate: draft.dueDate,
          price: draft.price,
        );
      }
    }
    throw Exception('Could not find a free order number');
  }

  @override
  Future<void> setStatus(TailorOrder order, OrderStatus status) {
    final now = FieldValue.serverTimestamp();
    final batch = _db.batch()
      ..update(_orders.doc(order.code), {
        'status': status.name,
        'updatedAt': now,
      })
      ..update(_db.collection(AppConfig.tracking).doc(order.code), {
        'status': status.name,
        'updatedAt': now,
      });
    return batch.commit();
  }

  @override
  Future<void> requestRider(Tailor tailor, List<TailorOrder> orders) {
    final now = FieldValue.serverTimestamp();
    // Everything a rider needs to find the shop, copied onto the order so
    // the rider app reads one document.
    final pickup = {
      'shopName': tailor.shopName,
      'phone': tailor.phone,
      'address': tailor.address,
      'lat': tailor.lat,
      'lng': tailor.lng,
      'photos': tailor.workshopPhotos,
    };
    final batch = _db.batch();
    for (final o in orders) {
      batch
        ..update(_orders.doc(o.code), {
          'status': OrderStatus.awaitingRider.name,
          'pickup': pickup,
          'riderRequestedAt': now,
          'updatedAt': now,
        })
        ..update(_db.collection(AppConfig.tracking).doc(o.code), {
          'status': OrderStatus.awaitingRider.name,
          'updatedAt': now,
        });
    }
    return batch.commit();
  }

  TailorOrder _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return TailorOrder(
      code: doc.id,
      tailorId: d['tailorId'] as String,
      shopName: d['shopName'] as String? ?? '',
      customerName: d['customerName'] as String? ?? '',
      customerPhone: d['customerPhone'] as String? ?? '',
      photoUrl: d['photoUrl'] as String?,
      notes: d['notes'] as String? ?? '',
      status: OrderStatus.fromName(d['status'] as String?),
      // Pending server timestamps read as null for a moment.
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      dueDate: (d['dueDate'] as Timestamp?)?.toDate(),
      price: d['price'] as String?,
    );
  }
}
