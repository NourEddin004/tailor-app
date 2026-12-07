# Tailor app (partners)

The tailor side of the tailoring delivery platform for Jordan (working name
**غُرزة / Ghurza**, not final). Built for tailors in their 40s to 60s:
Arabic only, right to left, very large text and buttons, one question per screen.

## What a tailor does

1. **Sign in once** with their phone number and a 6-digit PIN (the admin creates the account).
2. Tap the big **طلب جديد** (new order) button.
3. Four short steps, one per screen: customer **name**, customer **phone**, **photo** of the piece, **what it needs** (tap ready-made notes like تقصير or تضييق, or type).
4. The app shows a big **6-digit order number** (e.g. `482 915`) to give the customer,
   with one button to send it to the customer on **WhatsApp**.
5. On the home screen, each order shows its status. Open it and tap one big button to move it:
   مستلَمة (received) → قيد الشغل (working) → جاهزة (ready) → تم التسليم (delivered).
   When it becomes ready, WhatsApp opens with a "your piece is ready" message.

## Changing the name

Everything brand-related is in `lib/core/brand.dart` (name, colors). The app's
text is all in `lib/core/strings.dart`.

## Run it

```bash
# With sample data, no Firebase needed (PIN: 123456, any Jordanian mobile number)
flutter run --dart-define=USE_FAKE_DATA=true

# With Firebase + Cloudinary
flutter run \
  --dart-define=CLOUDINARY_CLOUD=<cloud name> \
  --dart-define=CLOUDINARY_PRESET=<unsigned preset>
```

Firebase setup: add `android/app/google-services.json` and
`ios/Runner/GoogleService-Info.plist` (or run `flutterfire configure`), enable
**Email/Password** sign-in, and deploy `firebase/firestore.rules` and
`firebase/firestore.indexes.json`.

## Data (shared with the customer and rider apps)

| Collection | Who reads it | What's in it |
|---|---|---|
| `tailors/{uid}` | the tailor | `shopName`, `phone`, `active` |
| `orders/{code}` | only the tailor who made it | customer name and phone, photo URL, notes, `status`, `tailorId`, dates |
| `tracking/{code}` | anyone with the number (one at a time, no listing) | `shopName`, `status`, `updatedAt` only |

The customer app shows the status by reading `tracking/{order number}`.
Status values: `received`, `working`, `ready`, `delivered`.

Add a tailor account: see `tools/add_tailor.mjs`.

## Tests

```bash
flutter analyze && flutter test
```
