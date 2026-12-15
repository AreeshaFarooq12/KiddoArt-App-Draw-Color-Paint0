# KiddoArt – Draw, Color & Paint (Flutter + Supabase)

Bachon ke liye drawing, coloring aur learning app.

## Features
| Area | Kya hai |
|---|---|
| Screens | Splash, Onboarding (pehli baar), Login/Signup, Dashboard, Create, Gallery, Awards, Profile, Settings, Notifications, Search |
| Navigation | Bottom Navigation Bar (5 tabs) + smooth page transitions |
| Database (Supabase) | Auth, profiles, drawings, activities (progress), achievements, notifications, settings |
| Unique features | 🦋 Mirror brush (symmetry), 🌈 Rainbow brush, 🎯 Daily Challenge (+30 ⭐), 🔥 Streak, level system, 9 badges, confetti celebration, weekly activity chart |
| Account | Signup, login, forgot password, change password, change name, avatar, guest mode |
| Quality | Form validation, loading indicators, error messages, Row Level Security |

Full detail: `docs/PROJECT_REPORT.md`

---
## A) Zaroori software (pehli baar)
1. **Flutter SDK** (3.19 ya naya): https://docs.flutter.dev/get-started/install
2. **Android Studio** (Android SDK + emulator) ya **VS Code** + Flutter extension
3. **Git**: https://git-scm.com
4. Check: `flutter doctor` – sab ✔ hona chahiye (Android licenses: `flutter doctor --android-licenses`)

## B) Supabase setup
1. https://supabase.com -> account -> **New project** (name `kiddoart`, DB password save karo, region chuno).
2. **SQL Editor -> New query**: `supabase/schema.sql` ka poora text paste karo -> **Run** (Success aana chahiye).
3. **Authentication -> Sign In / Providers -> Email**: testing ke liye **Confirm email = OFF**.
4. **Project Settings -> API**: `Project URL` aur `anon public` key copy karo.
5. `lib/supabase_config.dart` mein paste karo. (`service_role` key kabhi app mein mat daalo!)

## C) Project banao aur run karo
```bash
flutter create --org com.yourteam --project-name kiddoart kiddoart
cd kiddoart
```
Zip se ye cheezen naye `kiddoart` folder mein copy/replace karo:
- `lib/` (poora), `assets/` (poora), `pubspec.yaml`, `supabase/`, `docs/`, `README.md`
- naye project ka `test/` folder delete kar do

```bash
flutter pub get
dart run flutter_launcher_icons     # KiddoArt ka logo app icon ban jata hai (Flutter logo ki jagah)
```
**Android permissions + app name** – `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<application android:label="KiddoArt" ...>
```
**Run:**
```bash
flutter run -d chrome     # browser (sabse aasan)
flutter run               # connected phone / emulator
```

## D) Pehla test
1. Onboarding slides -> Get Started -> **Create Account** -> Sign Up
2. Free Draw -> 🦋 Mirror / 🌈 Rainbow try karo -> Save -> confetti 🎉
3. Supabase -> **Table Editor**: `drawings`, `activities`, `achievements`, `notifications` mein rows dikhengi
4. Logout -> Login: sab data wapas aata hai

## E) Common errors
| Error | Hal |
|---|---|
| "Supabase setup baqi hai" | `supabase_config.dart` mein keys daalo |
| `Invalid login credentials` | Galat password ya email confirm nahi (B-3) |
| `relation "profiles" does not exist` | `schema.sql` run nahi hui |
| Images nahi dikhti | `flutter pub get`, phir app **stop karke dobara run** (hot reload se assets nahi aate) |
| Icon Flutter wala hi hai | `dart run flutter_launcher_icons`, phir app uninstall/reinstall |
| `ListenableBuilder` / `Badge` not found | `flutter upgrade` |
| Android minSdk error | `android/app/build.gradle` mein `minSdk = 21` |

Aage: `docs/TEAM_GITHUB.md` (3 members + GitHub), `docs/TESTING_AND_RELEASE.md` (testing, release build, Play Store).
