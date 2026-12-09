# Tailor app (partners)

The tailor side of the tailoring delivery platform for Jordan (working name
**غُرزة / Ghurza**, not final). Built for tailors in their 40s to 60s:
Arabic only, right to left, very large text and buttons, one question per screen.

## What a tailor does

1. **Sign in once** with their phone number and a 6-digit PIN (the admin creates the account).
2. Tap the big black **طلب جديد** (new order) button.
3. Four short steps, one per screen: customer **name**, **phone**, **photo** of the piece,
   then **what it needs** (tap ready-made notes like تقصير or تضييق), an optional **due date**
   (today, tomorrow, in 2 days, in a week) and an optional **price** in JOD.
4. The app shows a big **6-digit order number** to give the customer, with one button to send it on **WhatsApp**.
5. Orders sit in four tabs: **بالشغل** (in work, sorted by due date, overdue flagged),
   **جاهزة** (ready), **بالتوصيل** (with delivery), **المنتهية** (done).
6. When pieces are ready the tailor either hands them over in the shop, or taps
   **اطلب سائق للتوصيل** (one order or all at once). The order goes to the riders' board
   with the shop name, phone, written address, GPS pin and workshop photos.
7. **Settings**: account (owner name, phone), shop (name, location, photos, hours, about),
   app (text size, notifications, language), help, and a red sign out.

Status flow: `received → working → ready → awaitingRider → withRider → delivered`
(from `ready` it can also go straight to `delivered` when the customer collects it).

## Design system

Calm, flat and high-contrast, for tired eyes in a busy shop:

- **60/30/10**: warm white and greys (`#F6F6F4`, `#FFFFFF`), black ink (`#111111`),
  and one accent, **saffron `#F2B21B`**. Saffron is the **brand color for all three apps**
  (tailor, customer, rider) and is used only for "needs attention / next step"
  (ready count, progress, request rider), never for decoration.
- Status colors always come with a word, never color alone.
- Font: IBM Plex Sans Arabic (400/500/600/700). Base text 17 to 18, buttons 64 high, touch targets 48+.
- Black primary buttons, hairline borders, radius 16 (24 for sheets).
- Text size setting (normal, large, larger) scales the whole app.

All tokens are in `lib/core/brand.dart` and `lib/core/theme.dart`. Shared pieces in `lib/widgets/ui.dart`.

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
| `tailors/{uid}` | the tailor (later: customers see the public profile) | `shopName`, `ownerName`, `phone`, `active`, `address`, `lat`, `lng`, `workshopPhotos`, `opens`, `closes`, `about`, `rating`, `ratingCount` |
| `orders/{code}` | only the tailor who made it (later: the assigned rider) | customer name and phone, photo URL, notes, `dueDate`, `price`, `status`, `tailorId`, dates, and when a rider is requested `pickup` {shopName, phone, address, lat, lng, photos} + `riderRequestedAt` |
| `tracking/{code}` | anyone with the number (one at a time, no listing) | `shopName`, `status`, `updatedAt` only |

The customer app shows the status by reading `tracking/{order number}`.
Status values: `received`, `working`, `ready`, `awaitingRider`, `withRider`, `delivered`.

Add a tailor account: see `tools/add_tailor.mjs`.

## Tests

```bash
flutter analyze && flutter test
```
