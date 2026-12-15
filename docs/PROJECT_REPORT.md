# KiddoArt – Project Report (summary)

## Architecture
```
Flutter UI (pages)  ->  AppState (ValueNotifier)  ->  DbService  ->  Supabase (Auth + Postgres + RLS)
```
- **AppState**: memory state, UI isko listen karta hai (ValueListenableBuilder/ListenableBuilder).
- **DbService**: Supabase se saari baat-cheet (login, load, save, delete, badges, notifications).
- **Guest mode**: DbService logged-in na ho to sirf memory use karta hai.

## Database tables (`supabase/schema.sql`)
| Table | Kaam | Mukhya columns |
|---|---|---|
| `auth.users` | Supabase ka built-in login | email, password hash |
| `profiles` | User profile + settings | name, avatar, stars, theme_mode, seed_index, sound, music, notifications |
| `drawings` | Saved artwork | title, strokes (jsonb), canvas_width/height, created_at |
| `activities` | Bachay ka progress | type (draw/coloring/lesson/mix/challenge), detail, stars |
| `achievements` | Unlock hue badges | badge_key (unique per user) |
| `notifications` | In-app notifications | title, body, icon, read |

Security: har table par **Row Level Security** – `auth.uid() = user_id`. Signup par trigger profile + welcome notification banata hai.

## Rewards logic
- Draw +10 ⭐, Coloring +10, Lesson +10, Magic Mix +5, Daily Challenge +30 (roz ek baar)
- Level = stars ÷ 50 + 1; streak = lagatar activity ke din
- 9 badges (`lib/badges.dart`): drawings 1/5/10/20, colorist, learner, challenger, streak 3, 100 stars

## Unique features
1. **Mirror brush** – ek taraf draw karo, doosri taraf aks banta hai (symmetry, butterfly/face banana aasan).
2. **Rainbow brush** – har chhote segment ke baad rang badalta hai.
3. **Daily Challenge** – roz naya topic, bonus stars.
4. **Streak + weekly chart** – bachon ko roz wapas aane ki wajah.
5. **Confetti celebration + bouncing mascot** animations.

## Screens
Splash, Onboarding, Login/Signup, Home (dashboard), Create, Free Draw, Coloring, Learn to Draw, Magic Mix, Gallery, Achievements, Notifications, Search, Profile, Settings.

## Future work
Stickers collection, Magic Trace, Story World, sound effects, parent dashboard, image export/share, Supabase Storage mein PNG thumbnails.
