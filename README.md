# Finance Tracker

Finance Tracker is a Flutter + Supabase app for managing multiple wallets/accounts and tracking check-in/check-out transactions per account with search, filters, and PDF export.

## Features

- Email/password authentication with Supabase Auth
- Multi-account wallet management (create, delete, list)
- Transaction tracking per account (check-in and check-out)
- Real-time search by title, amount, note
- Date filters: all, today, week, month, year
- Summary totals: check-in, check-out, balance
- PDF export with filter and date range
- Responsive UI with `flutter_screenutil`

## Screenshots

Add at least 3 screenshots in this section.

- Home screen
- Account detail screen
- Add transaction screen

## Tech Stack

- Flutter (Dart)
- GetX (state + navigation)
- Supabase (Auth + PostgreSQL)
- `pdf`, `path_provider`, `share_plus`

## Database Schema

### `accounts`

- `id` UUID (PK)
- `user_id` UUID (`auth.users` FK, cascade delete)
- `name` TEXT
- `created_at` TIMESTAMPTZ

### `transactions`

- `id` UUID (PK)
- `account_id` UUID (`accounts` FK, cascade delete)
- `user_id` UUID (`auth.users` FK, cascade delete)
- `type` TEXT (`check_in`, `check_out`)
- `title` TEXT
- `amount` DECIMAL(12,2)
- `note` TEXT nullable
- `created_at` TIMESTAMPTZ

### RLS

RLS is enabled so each user can access only their own rows.

## Setup

1. Clone this repository.
2. Run:
   - `flutter pub get`
3. Create a Supabase project.
4. Open Supabase SQL Editor and run `schema.sql` from this repository.
5. Provide Supabase keys using `--dart-define`:
   - `SUPABASE_URL`
   - `SUPABASE_ANON_KEY`
6. Run the app:
   - `flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`

## Build APK (release)

- `flutter build apk --release`

APK output:
- `build/app/outputs/flutter-apk/app-release.apk`
