import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/config.dart';
import 'tailor.dart';

abstract interface class AuthRepository {
  /// The signed-in tailor, or null. Tailors stay signed in until they log out.
  Future<Tailor?> current();

  /// Returns null when the phone or PIN is wrong.
  Future<Tailor?> signIn(String phone, String pin);

  /// Saves the workshop details riders and customers see.
  Future<void> saveProfile(Tailor tailor);

  Future<void> signOut();
}

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  @override
  Future<Tailor?> current() async {
    final user = _auth.currentUser;
    return user == null ? null : _load(user.uid);
  }

  @override
  Future<Tailor?> signIn(String phone, String pin) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: AppConfig.loginEmail(phone),
        password: pin,
      );
      final tailor = await _load(cred.user!.uid);
      if (tailor == null) await _auth.signOut(); // not a tailor account
      return tailor;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'network-request-failed') rethrow;
      return null;
    }
  }

  @override
  Future<void> saveProfile(Tailor tailor) => _db
      .collection(AppConfig.tailors)
      .doc(tailor.id)
      .update({...tailor.profileFields(), 'updatedAt': FieldValue.serverTimestamp()});

  @override
  Future<void> signOut() => _auth.signOut();

  Future<Tailor?> _load(String uid) async {
    final doc = await _db.collection(AppConfig.tailors).doc(uid).get();
    final d = doc.data();
    if (d == null || d['active'] == false) return null;
    return Tailor.fromMap(uid, d);
  }
}

/// Sample-data mode: any phone with PIN 123456 signs in.
class FakeAuthRepository implements AuthRepository {
  Tailor? _tailor;

  @override
  Future<Tailor?> current() async => _tailor;

  @override
  Future<Tailor?> signIn(String phone, String pin) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (pin != '123456') return null;
    return _tailor = Tailor(
      id: 'demo-tailor',
      shopName: 'خياطة أبو محمد',
      ownerName: 'محمد الخطيب',
      phone: phone,
      address: 'عمّان، جبل الحسين، شارع خالد بن الوليد، بجانب مخبز الأمل',
      lat: 31.9632,
      lng: 35.9216,
      opens: '09:00',
      closes: '21:00',
      about: 'خبرة ٢٥ سنة بتفصيل البدلات وتعديل الفساتين',
      rating: 4.8,
      ratingCount: 37,
    );
  }

  @override
  Future<void> saveProfile(Tailor tailor) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    _tailor = tailor;
  }

  @override
  Future<void> signOut() async => _tailor = null;
}
