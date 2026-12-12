<div align="center">

# Music Collection

**A cross-platform music library and discovery app built with Flutter and Supabase.**

Organize your favourite songs, build playlists, and explore your listening preferences — without needing a streaming subscription.

[**Try the Web App**](https://inft3101-music-collection.vercel.app/)

**Flutter · Dart · Supabase · PostgreSQL · Vercel · Android · Web**

</div>

---

## Overview

Music Collection is a group-developed application. It provides a personal space to browse a curated music catalog, save songs to an account, organize playlists, and visualize collection statistics.

The application runs in a web browser or as an Android APK. It is a **music organizer, not an audio streaming or playback service**.

## Features

| Feature | Description |
| --- | --- |
| **Authentication** | Register and sign in using email and password through Supabase Auth. |
| **Home dashboard** | See the five most recently saved songs and shortcuts to Library, Playlists, and Statistics. |
| **Discover** | Browse the shared song catalog, search by title or artist, and filter by genre or release year. |
| **Song details** | View album artwork, artist, title, genre, and release year; save/unsave a song or add it to a playlist. |
| **Personal library** | Browse the songs saved to your account in a scrollable grid. |
| **Playlists** | Create, rename, and delete playlists; add or remove individual songs. |
| **Statistics** | View saved-song totals, genre distribution, top artists, and collection additions over time. |
| **Appearance settings** | Select light, dark, or system theme and an accent colour; save preferences to your account. |

## Screenshots

### Login

![Login screen](docs/screenshots/login.png)

### Register

![Register screen](docs/screenshots/register.png)

### Home

![Home screen](docs/screenshots/home.png)

### Library

![Library screen](docs/screenshots/library.png)

### Discover

![Discover screen](docs/screenshots/discover.png)

### Song Details

![Song Details screen](docs/screenshots/song_details.png)

### Playlists

![Playlists screen](docs/screenshots/playlists.png)

### Playlist Details

![Playlist Details screen](docs/screenshots/playlist_details.png)

### Statistics

![Statistics screen](docs/screenshots/statistics.png)

### Settings

![Settings screen](docs/screenshots/settings.png)

## Technology Stack

| Layer | Technology | Purpose |
| --- | --- | --- |
| Application | **Flutter / Dart** | Cross-platform UI, navigation, state, and business logic |
| Database | **Supabase (PostgreSQL)** | Song catalog, saved songs, playlists, and account preferences |
| Authentication | **Supabase Auth** | Email/password accounts and login sessions |
| Data security | **PostgreSQL Row Level Security (RLS)** | Restrict access to account-specific data |
| Artwork | **Image URLs / Supabase Storage** | Display album cover artwork |
| Web deployment | **Vercel** | Host the browser-accessible edition |
| Version control | **Git / GitHub** | Collaborative source control |

## How It Works

```text
Flutter app (Web / Android)
        |
        | Supabase client
        v
Supabase Auth  ---->  User session / user ID
        |
        v
Supabase PostgreSQL
  |-- songs                 Shared music catalog
  |-- saved_songs           Songs linked to user accounts
  |-- playlists             User-created playlists
  |-- playlist/song links   Playlist membership
  `-- user preferences      Saved appearance settings
```

The app reads the shared song catalog from Supabase. When someone saves a song or manages a playlist, the data is associated with their authenticated account. **Row Level Security** is used to restrict access to personal records. Statistics are calculated from the user's saved-song data, including timestamps for when songs were added.

The codebase separates screen widgets from reusable data-access services, including song and playlist operations.

## Try It

### Web (no installation)

Open **[Music Collection on Vercel](https://inft3101-music-collection.vercel.app/)** in a modern browser. Register or sign in with an email address and password. Internet access is required for Supabase-backed functionality.

### Android (APK)

If you have the project's APK, transfer it to a compatible Android device, open it, and follow Android's installation prompts. You may need to allow installation from the app used to open the APK. Launch **Music Collection** and sign in.

**Note:** The web and Android editions use the same account-based backend. Android-specific installation and networking should be tested on the target device.

## Run Locally

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) and Dart
- [Git](https://git-scm.com/)
- A supported browser (for web development) or an Android device/emulator
- Access to a **configured Supabase project** with the required tables, security policies, and song data

### 1. Clone the repository

```bash
git clone https://github.com/nsheldrake/music-collection.git
cd music-collection
```

### 2. Install packages

```bash
flutter pub get
```

### 3. Supabase configuration

The app uses Supabase for email/password authentication, the shared song catalog, and account-specific collections and preferences. The project includes client-side Supabase configuration in `lib/main.dart`; use the existing configured backend to run this version.

A separate Supabase instance requires the corresponding database tables, relationships, Row Level Security (RLS) policies, and song catalog to be set up before the application will function correctly.

Supabase project URLs and publishable keys are intended for client applications. **Never commit** database passwords, Supabase secret/service-role keys, or private signing credentials. Access to user data must be enforced using RLS policies.

### 4. Run the app

For web development:

```bash
flutter run -d chrome
```

For Android development, connect a device or start an emulator, then select it when running:

```bash
flutter devices
flutter run
```

### 5. Build an Android release APK

```bash
flutter build apk --release
```

The generated APK is typically located at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Test sign-in and database operations on the installed Android build before distributing it.

## Project Structure

The Flutter project organizes source code by responsibility. Key directories include:

```text
lib/
├── main.dart          # Application startup and Supabase initialization
├── screens/           # UI screens and navigation
├── services/          # Song and playlist database operations
└── theme/             # App themes and theme state
```

## Known Limitations & Future Improvements

- **No audio playback:** This is a catalog/collection app, not a streaming player. A future version could offer properly licensed previews or an authorized streaming integration.
- **Curated catalog:** It currently uses a limited music catalog. Integrating a suitable music API could expand discovery.
- **Internet required:** Most account-based operations depend on Supabase. Offline caching could make the experience more resilient.
- **Preset themes:** Allowing custom accent colours could expand personalization.
- **Platform-specific interaction:** Hover effects are best suited to mouse input; Android could use additional touch feedback.
- **Analytics:** Statistics could be expanded with more detailed trends and export options.

## Team & Contributions

Developed as a four-person project.

| Team member | Role | Contributions |
| --- | --- | --- |
| **Nathan Sheldrake** | Project Manager / Frontend and Backend Developer | Initialized the GitHub repository and Supabase project; implemented email authentication, Home, Library, Discover, and Song Details screens, including navigation, search/filtering, and save/unsave functionality; coordinated team progress. |
| **Yiwei Li** | UI/UX Designer / Frontend Developer | Developed light/dark/system themes, accent colour customization and persistence, reusable hover interactions, and consistent responsive styling. |
| **Aderinboye E Ayomide** | Backend Developer 1 – Database & Integration | Developed the playlist model, database access service, playlist creation/editing/deletion, Playlist and Playlist Details screens, song-to-playlist integration, and playlist security policies. |
| **Mohd Zaid N Shaikh** | Backend Developer 2 – Application Logic & Features | Implemented Statistics screen logic and visualizations for saved-song totals, genre distribution, top artists, and additions over time, including loading and error handling. |

---

<div align="center">

**Music Collection · 2026**

</div>
