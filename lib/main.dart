import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:http/http.dart' as http;
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/config.dart';
import 'features/auth/auth_repository.dart';
import 'features/orders/data/fake_orders_repository.dart';
import 'features/orders/data/firebase_orders_repository.dart';
import 'features/orders/data/photo_uploader.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ar');

  if (AppConfig.useFakeData) {
    final uploader = FakePhotoUploader();
    runApp(
      TailorApp(
        auth: FakeAuthRepository(),
        orders: FakeOrdersRepository(uploader),
        uploader: uploader,
      ),
    );
    return;
  }

  // Firebase reads its settings from android/app/google-services.json and
  // ios/Runner/GoogleService-Info.plist.
  await Firebase.initializeApp();
  final db = FirebaseFirestore.instance;
  final uploader = CloudinaryPhotoUploader(http.Client());
  runApp(
    TailorApp(
      auth: FirebaseAuthRepository(FirebaseAuth.instance, db),
      orders: FirebaseOrdersRepository(db, uploader),
      uploader: uploader,
    ),
  );
}
