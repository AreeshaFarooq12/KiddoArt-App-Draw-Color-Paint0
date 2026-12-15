# Team Work aur GitHub (3 members)

## 1. Zimmedariyan
| Member | Role | Files |
|---|---|---|
| **A – Backend & Accounts** | Supabase, auth, profile, settings | `supabase/schema.sql`, `lib/services/db_service.dart`, `lib/supabase_config.dart`, `pages/login_page.dart`, `auth_gate.dart`, `splash_page.dart`, `onboarding_page.dart`, `profile_page.dart`, `settings_page.dart` |
| **B – Creative Features** | Drawing/coloring/learning | `pages/draw_page.dart`, `coloring_page.dart`, `learn_page.dart`, `magic_mix_page.dart`, `categories_page.dart`, `gallery_page.dart`, `lib/widgets.dart` |
| **C – Dashboard & Engagement** | UI, rewards, QA, release | `pages/home_page.dart`, `main_shell.dart`, `achievements_page.dart`, `notifications_page.dart`, `search_page.dart`, `lib/badges.dart`, `assets/`, `docs/`, testing, Play Store |

Viva mein har member apna hissa explain kare (DB tables, ek feature ka flow, ek screen ka code).

## 2. GitHub setup (ek member = owner)
```bash
cd kiddoart
git init
git add .
git commit -m "Initial KiddoArt project"
git branch -M main
git remote add origin https://github.com/<username>/kiddoart.git
git push -u origin main
```
GitHub par: repo **Private** banao -> Settings -> Collaborators -> baaki 2 members ko add karo.

`.gitignore` (flutter create ne bana di hoti hai) mein `*.jks`, `key.properties` zaroor ho.

## 3. Baaki 2 members
```bash
git clone https://github.com/<username>/kiddoart.git
cd kiddoart
flutter pub get
```
Apni `supabase_config.dart` mein **same** URL/key rakho (same Supabase project = same database).

## 4. Roz ka workflow
```bash
git checkout main && git pull                 # naya code lo
git checkout -b feature/mirror-brush          # apni branch
# ... kaam ...
git add . && git commit -m "Add mirror brush"
git push -u origin feature/mirror-brush
```
GitHub par **Pull Request** kholo -> kisi doosre member se review -> **Merge**. `main` mein seedha push mat karo.

Conflict aaye to: `git pull origin main`, conflict wali file kholo, `<<<<<<<` markers theek karo, phir `git add . && git commit`.

## 5. Database badalna ho to
`supabase/schema.sql` mein change karo (idempotent rakho), commit karo, aur Supabase SQL Editor mein run karo. Baaki members ko batao.
