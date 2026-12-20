# Bhakti Marg — your daily path of devotion

A devotional app for every Indian tradition: virtual puja, naam jaap, sankalp vows,
likhit jaap, aartis and prayers, panchang, festivals, tirtha yatra, home-screen
widgets, in 11 languages. Built with Flutter, clean architecture and Cubit.

## What devotees get

| Area | Features |
| --- | --- |
| **Deities** | 69 deities, gurus and saints: Hindu (pan-Indian and regional: Vitthal, Khandoba, Ayyappa, Meenakshi, Jagannath, Khatu Shyam, Jhulelal…), Sikh (Waheguru, Guru Nanak Dev Ji, Guru Gobind Singh Ji), Jain (Mahavir, Parshvanath, Rishabhdev) and Buddhist. Filters by tradition and by 16 regions. Names in every language's script. |
| **Theme** | The whole app recolours to the chosen Ishta Devta (69 palettes), with a smooth cross-fade. |
| **Puja** | Step-by-step virtual puja (jal, tilak, pushp, dhoop, deep, naivedya, ghanti, shankh, aarti) with sounds, haptics and flower showers. Sikh entries offer Simran and Gurbani instead of murti puja. |
| **Naam jaap** | Digital mala (108 beads), targets, mala-complete chime, streaks, history and stats, 75 mantras. |
| **Sankalp** | Vows such as "Sava lakh jaap in 40 days" or "Hanuman Chalisa 108 paath". Jaap, likhit jaap and paath count towards a vow automatically, with a daily pace. |
| **Likhit jaap** | Write Ram, Radhe, Om, Waheguru and other names in a 108-name notebook. |
| **Prayers** | 39 aartis, chalisas, stotras, Gurbani and regional bhajans (Marathi, Gujarati, Bengali, Tamil…). Transliteration, meaning, font size, sharing and "Mark recited". |
| **Panchang** | Tithi, nakshatra, yoga, karana, sunrise, Rahu kaal and muhurat, calculated on the device for 20 cities. |
| **Festivals** | 52 festivals, including regional and Sikh/Jain ones (Baisakhi, Gurpurab, Pongal, Onam, Gudi Padwa, Durga Puja, Paryushan…). A *For you* filter by language and Ishta. Vrat calendar and evening-before reminders. |
| **Tirtha yatra** | 69 sacred places: Jyotirlingas, Char Dham, Shakti Peeths, Divya Desams, Ashtavinayak, Takhts, Jain and Buddhist tirthas. Visited and wishlist tracking with circuit progress, plus directions. |
| **Widgets** | Android *Daily Darshan* and *Jaap Counter* widgets; iOS WidgetKit source. |
| **Languages** | English, हिन्दी, मराठी, ਪੰਜਾਬੀ, ગુજરાતી, বাংলা, தமிழ், తెలుగు, ಕನ್ನಡ, മലയാളം, ଓଡ଼ିଆ. Fonts are bundled, so every script renders offline. |
| **Offline first** | Everything works without internet. Firestore is optional and adds account sync and online content updates. |

## Architecture

```
lib/
  app/            bootstrap, DI (get_it), router (go_router), root widget
  core/           theme, l10n-aware typography, services (ads, audio SFX,
                  notifications, home widget, entitlements), storage, widgets
  features/<name>/
    domain/       entities, repository contracts, use cases (pure Dart)
    data/         models, local/remote data sources, repository impls
    presentation/ cubits (+ Equatable states), pages, widgets
  l10n/           generated AppLocalizations (11 languages)
```

- **State**: one Cubit per screen; app-wide Cubits for settings, auth, favourites, audio, jaap and premium.
- **Errors**: repositories return `Either<Failure, T>` (fpdart) through `guard()`; the UI never sees exceptions.
- **Content**: `OfflineFirst` tries Firestore, then the local cache, then the JSON bundled in `assets/data`. Any remote failure falls back silently.
- **Features never import each other's data layers.** Cross-feature effects such as jaap counting towards a sankalp go through use cases. Entitlements live in `core`.

### Content generators (`tool/`)

Content is generated from Python tables, so it is easy to extend and review:

| Script | Output |
| --- | --- |
| `gen_l10n.py` + `l10n_table.py` | `lib/l10n/app_localizations.dart` (add a key with 11 translations; `{n}` = number placeholder) |
| `gen_deities.py` (+ `deities_*.py`) | `assets/data/deities.json`, `lib/core/theme/deity_palettes.g.dart`, mool-mantra jaap entries |
| `prayers_base.py`, `prayers_more.py` | `assets/data/prayers.json` |
| `gen_festivals.py` + `festival_dates.dart` | `assets/data/festivals.json`. Dates are derived with the app's own panchang engine (`dart run tool/festival_dates.dart`). |
| `gen_tirthas.py` | `assets/data/tirthas.json` |
| `gen_icon.py` | launcher icons for Android and iOS, plus `store/play_icon_512.png` |

## Run it

```bash
flutter pub get
flutter run                  # works offline with bundled content
flutter analyze              # clean
flutter test                 # 57 tests
```

### Tests (the QA suite)

- `test/core`: panchang maths (festival dates, sunrise, Ekadashi count) and all 11 languages.
- `test/features`: sankalp rules (pace, expiry, free-plan limit), likhit jaap, festival relevance, widget deep links.
- `test/data`: integrity of all bundled content (ids unique, every reference resolves, every deity named in every language and themed, tirtha coordinates inside India).
- `test/widgets/screens_smoke_test.dart`: the newer screens on a 320 px phone at 130% text in 5 scripts.
- `test/widgets/journey/`: **full-app journeys** in Hindi, Tamil, Punjabi, Marathi and English. Each one boots the real DI graph and visits about 21 screens, including marking a prayer as recited. Any exception or layout overflow fails the test.

## Setup before publishing

### 1. Package name and signing
- Change `applicationId` in `android/app/build.gradle.kts` (and the iOS bundle id) if you want your own, for example `com.yourname.bhaktimarg`. It cannot change after the first upload. If you change it, also update `AppConstants.androidPackage` and the Kotlin package folder.
- Create an upload key:
  `keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`
- Create `android/key.properties` (git-ignored) containing `storeFile`, `storePassword`, `keyAlias` and `keyPassword`.

### 2. Firebase (optional, for sync and online content)
```bash
dart pub global activate flutterfire_cli
flutterfire configure            # writes lib/firebase_options.dart and native configs
firebase deploy --only firestore:rules   # uses ./firestore.rules
cd tool/firestore && npm install && GOOGLE_APPLICATION_CREDENTIALS=key.json node upload_seed.mjs
```
Enable **Anonymous** and **Email/Password** sign-in in Firebase Auth. Without Firebase, the app runs fully offline with on-device storage.

### 3. AdMob
1. Create an app and three ad units (banner, interstitial, rewarded) in AdMob.
2. Replace the **test** app ids in `android/app/src/main/AndroidManifest.xml` (`com.google.android.gms.ads.APPLICATION_ID`) and `ios/Runner/Info.plist` (`GADApplicationIdentifier`).
3. Pass the unit ids at build time:
```bash
flutter build appbundle --release \
  --dart-define=ADMOB_BANNER_ANDROID=ca-app-pub-XXX/YYY \
  --dart-define=ADMOB_INTERSTITIAL_ANDROID=ca-app-pub-XXX/YYY \
  --dart-define=ADMOB_REWARDED_ANDROID=ca-app-pub-XXX/YYY
```
4. In AdMob, set up the **GDPR / UMP consent message** (the app already shows it through the UMP SDK) and add `app-ads.txt` to your website.

### 4. Bhakti Plus (in-app purchase)
In Play Console > Monetize, create:
- an in-app product with id `bhakti_plus_lifetime`, and
- a subscription with id `bhakti_plus_yearly` (one base plan, auto-renewing yearly).

Use the same ids in App Store Connect. Restore works from the paywall. For stronger protection against tampering, add server-side receipt verification (for example a Cloud Function calling the Play Developer API) before you rely on subscription revenue. The app currently trusts the store's purchase stream and caches the entitlement on the device.

### 5. iOS extras
Background audio, AdMob, SKAdNetwork and the `bhaktimarg://` scheme are already in `Info.plist`. For the widget, follow the steps at the top of `ios/BhaktiWidget/BhaktiWidget.swift`: add a Widget Extension target and the App Group `group.com.bhaktimarg.bhaktiMarg`.

## Play Store release checklist

- [ ] Your own `applicationId`, upload key and `key.properties`
- [ ] AdMob production ids and UMP consent message; `app-ads.txt` live
- [ ] Play Billing products created and **active**; purchase tested with a licence-tester account
- [ ] `version:` bumped in `pubspec.yaml` (for example `1.0.0+1`)
- [ ] `flutter build appbundle --release --dart-define=...`, then upload to **Internal testing** first
- [ ] Store listing: use `store/listing.md` and `store/play_icon_512.png`. Add a 1024×500 feature graphic and phone screenshots of home, puja, jaap, sankalp and festivals.
- [ ] Privacy policy URL: host `store/privacy_policy.md` (GitHub Pages works) and link it in Play Console
- [ ] Data safety form: answers are in `store/data_safety.md`
- [ ] Content rating questionnaire (expect *Everyone*). Target audience 13+, because the app shows ads.
- [ ] Ads declaration: *Yes, contains ads*
- [ ] Have a native speaker of each language review the translations and transliterated deity names before launch
- [ ] Add licensed aarti/bhajan recordings (see *Audio* below)

## Monetization strategy

The aim is revenue that never disturbs worship:

1. **AdMob, respectful by design**
   - No ads during puja or jaap.
   - Banners only on browsing screens (deity list, library, festivals).
   - Interstitials only at natural breaks (after a completed puja or a saved jaap session), at most one every 3 breaks and 4 minutes apart.
   - A **rewarded** video gives 24 hours ad-free. It earns well and feels like a choice.
2. **Bhakti Plus**: no ads, unlimited sankalps (the free plan has 3 running at once) and the gold *Swarna* theme.
   - Suggested pricing for India: ₹299/year and ₹999 lifetime. Use Play's regional pricing for NRI markets.
   - Framed as *seva* that supports the app, which converts better with devotees than "premium".
3. **Next steps that devotees value** (validated against the leading apps: Sri Mandir, myBhakti, Rishiora):
   - Paid **puja / chadhava booking** at partner temples, and **prasad delivery**: the top earner for leading apps, but it needs temple partnerships and operations.
   - **Audio packs** with licensed aartis, bhajans and katha recordings sold as Plus content.
   - **Festival content drops** (a guided 9-day Navratri sadhana, Shravan Somvar, Kartik maas), offered as free trials into Plus.
   - **Daily streak + share cards** (WhatsApp status images of today's darshan) for organic growth, which keeps cost per install low.

Play policy notes:
- Don't take donations "for a temple" unless you are that organisation or have its written consent.
- Keep ads away from children's audiences.
- Don't incentivise ratings.

## Audio

The app ships with original bell, shankh, bead and Om drone sounds. Aarti and bhajan recordings are **not** bundled, because most published recordings are copyrighted.

Add licensed or self-recorded MP3s by setting `audioUrl` on a prayer in Firestore. The player handles streaming, background playback, lock-screen controls and a mini player.

## Known limitations

- Panchang is computed on the device (Meeus algorithms) and matches published panchangs to within minutes. Festival dates can differ by a day between regional traditions, and the app labels such dates *tentative*.
- UI translations and transliterated deity names were produced programmatically and checked for script correctness, but they still need a native-speaker review.
- The Android and iOS native builds (Gradle, Xcode) have not been compiled in the environment where this was written. Run `flutter build appbundle` locally and fix anything platform-specific before uploading.
