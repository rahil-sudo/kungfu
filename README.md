# DragonFist — Kung-Fu Class Management System

A production-ready Flutter app for managing kung-fu classes, built with **Supabase**, **Riverpod 2.x**, **go_router**, and **Material 3**.

---

## ✨ Features

| Role | Features |
|------|----------|
| **Student** | Dashboard, attendance calendar, fees tracker, profile |
| **Teacher / Admin** | Full student CRUD, batch attendance, weekly schedule, fee reminders |

---

## 🚀 Setup Steps

### 1. Create a Supabase Project

1. Go to [supabase.com](https://supabase.com) → **New Project**
2. Note your **Project URL** and **Anon Key** from **Settings → API**

### 2. Set Up the Database

1. In your Supabase dashboard, open the **SQL Editor**
2. Paste the entire contents of `supabase_schema.sql` and click **Run**
3. This creates all tables with Row Level Security policies

### 3. Enable Email/Password Auth

1. Go to **Authentication → Providers**
2. Ensure **Email** provider is enabled
3. Optionally disable "Confirm email" during development

### 4. Configure the Flutter App

Open `lib/main.dart` and replace the placeholder values:

```dart
await Supabase.initialize(
  url: 'https://YOUR_PROJECT_ID.supabase.co',  // ← your URL
  anonKey: 'YOUR_SUPABASE_ANON_KEY',            // ← your anon key
);
```

### 5. Download Fonts

Since this project uses Google Fonts via the `google_fonts` package, fonts will be downloaded automatically at runtime OR you can bundle them manually:

1. Download from [fonts.google.com](https://fonts.google.com):
   - **Rajdhani** (Regular, Medium, SemiBold, Bold)
   - **Inter** (Regular, Medium, SemiBold)
2. Place `.ttf` files in `assets/fonts/`

### 6. Install Dependencies & Run

```bash
flutter pub get
flutter run
```

For code generation (Riverpod generators):
```bash
dart run build_runner build --delete-conflicting-outputs
```

---

## 🌱 Seed the Database

Run the seed script to populate Supabase with sample data:

1. Open `seed_data.dart`
2. Replace `_supabaseUrl` and `_serviceRoleKey` (get Service Role key from **Settings → API**)
3. Run:

```bash
dart run seed_data.dart
```

**Created accounts** (password: `DragonFist@123`):
| Role | Email |
|------|-------|
| Teacher | sensei@dragonfist.com |
| Student | rahul@dragonfist.com |
| Student | priya@dragonfist.com |
| Student | arjun@dragonfist.com |

---

## 🏗️ Project Structure

```
lib/
├── main.dart                 # Entry point
├── app.dart                  # MaterialApp.router
├── core/
│   ├── theme/                # Colors, text styles, ThemeData
│   ├── router/               # GoRouter + named routes
│   ├── utils/                # Formatters, validators
│   └── widgets/              # Shared UI components
└── features/
    ├── auth/                 # Splash + Login + AuthProvider
    ├── student/              # 4-tab student dashboard
    └── teacher/              # 5-tab teacher dashboard
```

---

## 📡 Push Notifications (FCM)

To enable FCM push notifications:

1. Create a **Firebase project** and add an Android/iOS app
2. Download `google-services.json` → `android/app/`
3. Download `GoogleService-Info.plist` → `ios/Runner/`
4. Create a **Supabase Edge Function** that calls FCM HTTP API when the settings screen sends a reminder

---

## 🔐 Security Notes

- **Never** commit your `serviceRoleKey` — it bypasses all RLS policies
- Row Level Security is enabled on all tables
- Students can only read their own records
- Teachers have full read/write access

---

## 📦 Key Dependencies

| Package | Purpose |
|---------|---------|
| `supabase_flutter` | Auth + Database |
| `flutter_riverpod` | State management |
| `go_router` | Navigation |
| `google_fonts` | Rajdhani + Inter typography |
| `flutter_animate` | Entrance animations |
| `shimmer` | Loading placeholders |
| `intl` | Date/currency formatting |
| `shared_preferences` | Role caching |
| `cached_network_image` | Profile images |
| `uuid` | Unique ID generation |
