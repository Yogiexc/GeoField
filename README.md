# GeoField 🌍

GeoField is a modern, enterprise-grade mobile application designed for field workers to access, explore, and update geospatial information directly from their mobile devices. 

Built as a **mobile-first field application**, GeoField transforms web-based geospatial information systems into a reliable, offline-capable tool for government, enterprise, and field-operation teams.

## ✨ Key Features

- 🗺️ **Interactive Maps**: High-performance interactive maps using OpenStreetMap tiles.
- 📍 **Location Awareness**: Real-time GPS tracking and object proximity.
- 📋 **Task Management**: Streamlined field operations with assigned tasks (In Progress, Completed, etc.).
- 📸 **Field Evidence**: Camera integration to capture and upload visual evidence from the field.
- 📶 **Offline Sync**: Robust offline-first architecture. Tasks and evidence are queued in Local Storage when offline, and automatically synced in the background when connectivity returns.
- ☁️ **Cloud Database**: Integrated with Supabase for real-time Postgres database backend.
- 📱 **Device Preview**: Built-in responsive testing for various mobile frames natively on desktop.

## 🛠️ Tech Stack

- **Framework**: Flutter
- **State Management**: Riverpod (AsyncNotifier)
- **Backend / Database**: Supabase (PostgreSQL)
- **Map Engine**: `flutter_map`
- **Network / Storage**: `connectivity_plus`, `shared_preferences`

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (v3.10+)
- Dart SDK
- Supabase Account (for backend setup)

### Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/Yogiexc/GeoField.git
   cd GeoField
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Configure Supabase:
   Update the `url` and `publishableKey` inside `lib/main.dart` with your Supabase credentials:
   ```dart
   await Supabase.initialize(
     url: 'YOUR_SUPABASE_URL',
     publishableKey: 'YOUR_SUPABASE_ANON_KEY',
   );
   ```

4. Run the app (Windows Desktop with Device Preview recommended for development):
   ```bash
   flutter run -d windows
   ```

## 🏗️ Architecture

GeoField follows a **Feature-First Architecture** driven by Riverpod:
- `lib/features/`: Contains domain-driven modules (`auth`, `evidence`, `home`, `map`, `objects`, `sync`, `tasks`, `user`).
- Each feature contains its own `presentation` (UI & Controllers), `domain` (Models), and `data` (Repositories).
- `lib/core/`: Contains app-wide configurations like Routing (`go_router`) and Theming.

---
*Built with ❤️ for field workers.*
