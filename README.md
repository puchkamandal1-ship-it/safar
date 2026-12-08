# Safar — Trip Planner

Ek Android app (Flutter): **kahan se → kahan jana hai → kitne din** daalo, app poora plan bana dega:

- **Multi-city:** ek trip me 3-4 shehar (jaise Delhi → Jaipur → Udaipur → Delhi), har shehar ke alag din
- Rasta aur distance (live road distance jab internet ho), Google Maps route button
- Bike / car / bus / train / flight — sab options hamesha dikhte hain;
  jo is doori par nahi chal sakta wo "Not available" (grey) hota hai,
  baaki me se khud select karo, budget turant badalta hai
- **Booking links:** redBus, IRCTC, Uber/Ola, Google Flights, MakeMyTrip — tap karke book karo
- Hotel ka estimate (area, per night, kitni raat) + Google hotels / MakeMyTrip links
- Khana, local taxi, ghumne ka kharcha, buffer — total budget + per person
- Din-wise itinerary (aapke destination ke famous spots ke saath)
- **Packing list:** tick karte jao, progress bar ke saath (phone me save)
- **Kharche ka tracker:** trip ke dauran actual kharch likho, budget vs spent
- **PDF plan:** share / save as PDF (WhatsApp par bhejne ke liye)
- Plan copy kar ke WhatsApp par paste karne ka option
- Pichle plans phone me save
- Apna app icon aur brand splash screen
- **Naya look (Tarzan Way style):** cream + deep-green palette, serif headings
  ("Aapka trip. Aapka vibe."), hero + search card, vibe chips, curated destination
  cards, ready-made trip cards, "kaise kaam karta hai" aur travel toolkit
- **Koi login / signup nahi** — app kholo, plan banao, bas

## Naya look kya hai?

- `lib/theme.dart` — cream `#FAF5EC`, paper `#FFFCF6`, deep green `#0A3A30`,
  terracotta `#E07A3C`; Fraunces (headings) + Inter (body) fonts `assets/fonts/` me
  (dono SIL Open Font License, license `assets/fonts/OFL.txt` me)
- `lib/data/curated.dart` — 16 destination cards + 10 ready-made trips
  (Royal Rajasthan, Leh ka adrenaline, Kerala family cruise...) with per-person estimate
- `lib/widgets/scene_art.dart` — mountain/beach/heritage/backwater/desert/city art
  canvas se banti hai, isliye internet photo ke bina bhi kabhi nahi tootegi
- Home screen me hero, trip vibe (Solo/Couple/Friends/Family), destination carousel,
  trip filters (Honeymoon / Family / Adventure / Quick escape / Premium), saved plans

## Screens

Home (landing + plan form) • Result (plan + budget) • Packing list • Kharche ka hisaab • PDF/print view.

## Browser me design dekhna (phone par)

1. File manager se `safar/preview/index.html` kholo → **Chrome** chuno.
2. Bas — poora naya look wahi chal raha hai: hero, destination cards, trip cards,
   plan form, result, packing, kharche aur print view. Koi login nahi.
3. Yeh demo offline bhi chalta hai; sirf fonts pehli baar internet se aate hain,
   warna phone ka serif font use ho jata hai.

> Rates average market rates par **estimate** hain, live ticket price nahi.
> Live price ke liye IRCTC / redBus / MakeMyTrip ki paid API chahiye hoti hai.

## Phone par app kaise banayein (bilkul aasan)

### Tarika 1 — GitHub se APK (computer ki zaroorat nahi)

1. GitHub par free account banao → **New repository** → naam `safar` → Create.
2. Repo me code daalein (do options):
   - **Sabse aasan:** mujhse bolein — main aapke GitHub account se seedha push kar dunga
     (phone par `gh auth login` se aap approve karte hain).
   - **Khud karna ho:**
     a) **Add file → Upload files** → `lib`, `preview`, `assets`, `android_res`, `tool` folders,
        `pubspec.yaml`, `README.md`, `.gitignore` drag karo → **Commit changes**.
        (`.github` jaisi chhupi folder browser me nahi dikhti, uske liye b) karein.)
     b) **Add file → Create new file** → file name me exactly likho:
        `.github/workflows/build.yml`
        → `github-build-workflow.txt` kholo, uska pura content copy karke paste karo → **Commit**.
3. Upar **Actions** tab kholo → "Build Android APK" chal raha hoga (~5 min).
4. Green tick aane par workflow kholo → neeche **Artifacts** → `safar-apk` download karo.
5. ZIP kholo → jo APK aapke phone ke CPU ke liye hai wahi install karo:
   - `app-arm64-v8a-release.apk` — 99% naye phones ke liye ✅
   - `app-armeabi-v7a-release.apk` — purane phone
6. Install karte waqt "Unknown sources / Install unknown apps" allow karna padega,
   aur Play Protect "unsafe app" ka warning de sakta hai — ye normal hai, "Install anyway" karein.

### Tarika 2 — Computer par

```bash
# Flutter install: https://docs.flutter.dev/get-started/install
git clone <aapka-repo>
cd safar
flutter create --platforms=android .
flutter pub get
# icon + splash (sirf pehli baar, ya workflow jaisa):
for d in mdpi hdpi xhdpi xxhdpi xxxhdpi; do
  cp "android_res/mipmap-$d/ic_launcher.png" "android/app/src/main/res/mipmap-$d/ic_launcher.png"
done
cp android_res/drawable/launch_background.xml android/app/src/main/res/drawable/
cp android_res/drawable-v21/launch_background.xml android/app/src/main/res/drawable-v21/
cp android_res/values/colors.xml android/app/src/main/res/values/
mkdir -p android/app/src/main/res/values-v31
cp android_res/values-v31/styles.xml android/app/src/main/res/values-v31/
dart tool/check.dart
flutter build apk --release --split-per-abi
# APK: build/app/outputs/flutter-apk/
```

### Debug / test mode

```bash
flutter run            # phone USB se juda ho to seedha chalega
flutter build apk --debug
```

## Project structure

```
lib/
  main.dart                 app start
  theme.dart                colors
  format.dart               ₹ formatting (Indian style)
  data/cities.dart          100+ cities: coordinates, tier, famous spots
  data/curated.dart         destination cards + ready-made trips + price helper
  widgets/scene_art.dart    canvas se scenic card art (6 styles)
  models/trip.dart          data classes + distance formula
  logic/planner.dart        kharcha engine + itinerary generator
  services/route_service.dart  Nominatim (city) + OSRM (road distance)
  services/pdf_service.dart    PDF plan banana + share
  storage/saved_trips.dart  pichle plans (shared_preferences)
  storage/packing_store.dart   packing list save
  storage/expense_store.dart   kharche save
  screens/home_screen.dart  landing + multi-city form
  screens/result_screen.dart  plan, budget, booking links
  screens/packing_screen.dart packing checklist
  screens/expenses_screen.dart budget vs actual
tool/check.dart             logic ke tests (dart tool/check.dart)
preview/index.html          browser me chalta interactive demo (naya look)
android_res/                app icon + splash files (CI copy karta hai)
assets/icon/                icon ka source (SVG + PNG)
assets/fonts/               Fraunces + Inter (offline bundle)
```

## Rates kahan se aate hain?

`lib/logic/planner.dart` ke upar constants hain — apne hisaab se badal sakte hain:

| Cheez | Rate |
|---|---|
| Bus | ₹1.9 / km / person |
| Train sleeper | ₹0.55 / km + ₹35 |
| Train 3AC/2AC | ₹1.35 / km + ₹75 |
| Cab | ₹13 / km + ₹250 base |
| Flight | ₹2600 base + ₹3.4 / km |
| Hotel metro / tourist / small | ₹3800 / ₹2400 / ₹1500 per room per night |
| Khana | ₹400 / ₹750 / ₹1600 per person per day |

## Aage kya add kar sakte hain

- Google Maps / Places API se asli hotel names + photos (API key chahiye)
- Booking.com / MakeMyTrip affiliate links se commission
- Cloud backup (optional — bina login ke bhi local-first)
- Offline maps
- Play Store ke liye alag release signing key (abhi fixed debug key use hoti hai,
  isliye naye APK purane app par seedha update ho jate hain — `signing/debug.keystore.b64`)
