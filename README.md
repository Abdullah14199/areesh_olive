# Areesh Olive — زيتون العريش

One Flutter codebase for the **Android app, iOS app and website** of Areesh Olive,
a store for cold-pressed olive oil from Al-Arish, Sinai. Payment is **Cash on Delivery only**.

- English + Arabic (full RTL), light / dark theme, remembered per device
- Responsive: bottom tabs on phones and tablets, a top navigation bar on desktop and web (≥1024 px)
- Clean Architecture (domain / data / presentation per feature) + **flutter_bloc**
- Firebase Auth (email + password) and Cloud Firestore
- Animations: staggered entrances, hero transitions, floating bottle, animated cart badge and progress

## Corners

| Corner | Route | Where to edit the content |
|---|---|---|
| Shop + product pages | `/shop`, `/shop/product/:id` | Firestore `products` (falls back to `product_local_data_source.dart`) |
| Recipes (each one promotes an Areesh oil) | `/recipes`, `/recipes/:id` | Firestore `recipes` (falls back to `recipe_local_data_source.dart`) |
| Value of olive oil | `/benefits` | `lib/features/content/content_data.dart` |
| Who we are and our values | `/about` | `lib/features/content/content_data.dart` |
| Cart → COD checkout → orders | `/cart`, `/checkout`, `/account/orders` | — |

> The brand story, values and prices are **draft copy**. Replace them with your real story and prices.

## Structure

```
lib/
  core/        di (get_it), router (go_router + auth guard), theme, l10n helpers, shared widgets
  features/
    auth/      domain (entity, repo contract, use cases) · data (Firebase) · presentation (AuthBloc, page)
    products/  domain · data (Firestore + starter catalogue) · presentation (ProductsBloc, shop, details)
    cart/      domain (CartPricing rules) · data (device storage) · presentation (CartBloc, page)
    orders/    domain (Order, PlaceCodOrder) · data (Firestore) · presentation (Checkout/Orders blocs)
    recipes/   domain · data · presentation
    content/ benefits/ about/ home/ account/ settings/
  l10n/        app_en.arb, app_ar.arb   (UI strings → `flutter gen-l10n`)
```

Delivery pricing lives in `CartPricing` (`lib/features/cart/domain/cart_domain.dart`):
60 EGP, free from 1,000 EGP.

## Connect Firebase (one time)

The app runs without Firebase in **browse-only mode**: the starter catalogue loads, but sign-in
and ordering show a "coming soon" message. To go live:

```powershell
firebase login:add            # sign in with the Google account that owns the-olive-oil-aressh
firebase login:use <that-email>
flutterfire configure --project=the-olive-oil-aressh --platforms=android,ios,web --android-package-name=com.areesh.areesh_olive --ios-bundle-id=com.areesh.areeshOlive --yes
```

This registers the Android, iOS and Web apps and overwrites `lib/firebase_options.dart`.

Then in the Firebase console:
1. **Authentication → Sign-in method → Email/Password → Enable**
2. **Firestore Database → Create database** (production mode, region `europe-west1` or the closest to Egypt)

And deploy the security rules:

```powershell
firebase deploy --only firestore:rules
```

### Seed the catalogue (optional; the starter data is built in)

```powershell
flutter test tool/export_seed_test.dart        # writes tool/seed/*.json
cd tool; npm install firebase-admin
node seed_firestore.mjs ..\service-account.json you@example.com   # 2nd arg = make that user admin
```

Admins (custom claim `admin: true`) can edit products and recipes and change order status
(`pending → confirmed → shipped → delivered / cancelled`) from the Firebase console.

### Firestore data

```
products/{id}  name{en,ar}, description{en,ar}, price, compareAtPrice?, volumeMl, categoryId, category{en,ar},
               highlights[{en,ar}], tastingNotes{en,ar}, imageUrl?, inStock, featured, sortOrder, accentColor
recipes/{id}   title, summary, ingredients[], steps[], tip  (all {en,ar}), minutes, servings, difficulty, productId
users/{uid}    name, email, phone, shipping{fullName, phone, city, address, notes}
orders/{id}    userId, lines[], subtotal, deliveryFee, total, paymentMethod:'cod', status, shipping, createdAt
```

Add a photo to any product or recipe by setting `imageUrl`; until then a drawn bottle is shown.

## Run & build

```powershell
flutter pub get
flutter run                         # phone / emulator
flutter run -d chrome               # website
flutter test                        # unit tests (cart pricing, blocs, localisation)
flutter build web --release; firebase deploy --only hosting
flutter build appbundle             # Play Store
flutter build ipa                   # App Store (on a Mac)
```

**Windows note:** keep the project in a short path such as `D:\StudioProjects\areesh_olive`.
Very long folder paths make `flutter build` fail.

## Known follow-ups

- Order totals are calculated on the device. Because every COD order is confirmed by phone this
  is acceptable for launch, but a Cloud Function that recalculates prices server-side is recommended.
- No admin dashboard yet. Orders are managed in the Firebase console.
- Replace the default launcher icons and splash with the brand logo (e.g. `flutter_launcher_icons`).
