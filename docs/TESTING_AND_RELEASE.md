# Testing, Release Build aur Google Play Store

## 1. Debug aur testing
```bash
flutter analyze            # code ki warnings/errors
flutter run                # debug mode, hot reload: r / hot restart: R
flutter run -d chrome
flutter devices
flutter test               # agar tests likhe hon
```
Debug: VS Code/Android Studio mein breakpoints, ya `debugPrint()`. Supabase errors: Dashboard -> **Logs**.

### Manual test checklist
- [ ] Splash -> Onboarding (sirf pehli baar) -> Login
- [ ] Signup (naya email), duplicate email error, chhota password error, galat email error
- [ ] Login / Logout / Forgot password email
- [ ] Guest mode: draw + save chalta hai, logout par data jata hai (expected)
- [ ] Free Draw: color, size, eraser, undo/redo, clear, Mirror, Rainbow, Save
- [ ] Save ke baad: Gallery mein dikhe, Supabase `drawings` mein row, +10 ⭐, notification
- [ ] Daily Challenge: +30 ⭐ sirf ek baar roz, dobara card "done"
- [ ] Coloring Done (+10), Learn lesson (+10), Magic Mix (+5), repeat par dobara star nahi
- [ ] Badges unlock + notification; Level up notification
- [ ] Search: topic aur drawing title
- [ ] Notifications: unread badge, mark read, clear
- [ ] Profile: avatar, naam, password change; Settings: theme/color/switches (logout-login ke baad yaad rahen)
- [ ] Internet band karke save: error message aaye, app crash na ho
- [ ] Dusre account se login: pehle user ka data nazar na aaye (RLS)
- [ ] Choti aur badi screen, portrait

## 2. Release ke liye tayari
1. **Package name** (unique): `android/app/build.gradle` -> `applicationId "com.yourteam.kiddoart"` (ya `flutter create --org com.yourteam` pehle hi se use karo).
2. **Version**: `pubspec.yaml` -> `version: 1.0.0+1` (har Play Store upload par `+N` barhao).
3. **App name/icon**: `android:label="KiddoArt"`, `dart run flutter_launcher_icons`.
4. **Internet permission** `AndroidManifest.xml` mein (README C).
5. Supabase: **Confirm email ON** + proper SMTP (Authentication -> Emails) production ke liye. Free project kuch din inactive rahe to pause ho sakta hai – demo se pehle dashboard kholkar check karo.

## 3. Signing key banao (sirf ek baar, SAFE rakho – kho diya to update nahi de sakte)
```bash
keytool -genkey -v -keystore ~/kiddoart-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```
`android/key.properties`:
```
storePassword=<password>
keyPassword=<password>
keyAlias=upload
storeFile=/full/path/kiddoart-upload.jks
```
(**GitHub par push mat karo**.) `android/app/build.gradle` mein signing config (Flutter docs: https://docs.flutter.dev/deployment/android#sign-the-app) add karo.

## 4. Build
```bash
flutter clean && flutter pub get
flutter build apk --release          # seedha phone par install (teacher ko dikhane ke liye)
flutter build appbundle --release    # Play Store ke liye (.aab)
```
Output: `build/app/outputs/flutter-apk/app-release.apk` aur `build/app/outputs/bundle/release/app-release.aab`.

## 5. Google Play Store
1. https://play.google.com/console -> developer account (**$25 one-time**, identity verification).
2. **Create app**: name *KiddoArt – Draw, Color & Paint*, Free, language.
3. **Target audience: Children** chuno -> Google **Families Policy** lagu hoti hai: ads/analytics SDK sirf approved, personal data kam se kam, parents ke liye clear info. Is app mein koi ads nahi – achha hai.
4. **Privacy Policy URL** zaroori (kya data lete ho: email, naam, drawings; kahan store: Supabase; kaise delete karwayen). Free page GitHub Pages / Google Sites par.
5. **Data safety** form: email, name, user content (drawings), app activity – "collected", encrypted in transit.
6. **Content rating** questionnaire (IARC) bharo.
7. Store listing: short description (80), full description, **icon 512x512**, **feature graphic 1024x500**, kam az kam 2–8 phone **screenshots**. Logo/illustrations `assets/images` se bana sakte ho.
8. Production/Testing track par `.aab` upload -> Review. **Naye personal accounts ko production se pehle closed testing** (kuch testers, kuch din) karni parti hai – Play Console mein current requirement dekh lo, ye policy badalti rehti hai.
9. Review mein aam taur par kuch din lagte hain.

## 6. Bachon ki app ke liye behtari (agar publish karna ho)
- Under-13 users ke liye signup parent ka email se ho; "parent gate" (math sawal) settings/logout par.
- Account/data delete ka tareeqa privacy policy mein likho (Supabase dashboard se ya email request).
