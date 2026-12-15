# Parcela Courir

A Flutter app for couriers: see assigned packages, follow each package's timeline on a map, and update its delivery status. There is no login; the courier is picked from a dropdown.

Architecture, task division and the project report are in [doc.md](doc.md).

## Requirements

- Flutter 3.47.2 (Dart 3.13.2)
- Google Chrome (the submitted build is web)

## Run

```bash
flutter pub get
flutter run -d chrome
```

The app uses the shared server `https://parcela.mgm-lab.net` and opens on courier `c1`.

The shared server is used by other teams too. Status changes and events you save there are permanent and visible to everyone.

## Run offline with the placeholder API

`mock_server/` mirrors the shared server with sample data, so you can work without touching shared data. From the project root, in its own terminal:

```bash
dart run mock_server/server.dart
```

Then, in a second terminal:

```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8080
```

Its data resets when it restarts.

| Variable | Default | Purpose |
|---|---|---|
| `PORT` | `8080` | Port of the placeholder API |
| `HOST` | `127.0.0.1` | Use `0.0.0.0` to reach it from a phone on the same network |
| `MOCK_DELAY_MS` | `0` | Slows every response, to show loading states |

## Build

```bash
flutter build web
python3 -m http.server 8000 --directory build/web
```

Open `http://localhost:8000`. The "Gunakan lokasi saya" button only works on `https` or `localhost`, and the browser asks for permission first.

## Test

```bash
flutter analyze
flutter test
```

The tests use fakes and the placeholder API, never the shared server.

## Configuration

| Setting | Where | Default |
|---|---|---|
| API address | `--dart-define=API_BASE_URL=...` | `https://parcela.mgm-lab.net` |
| Couriers in the dropdown | `AppConfig.courierIds` in `lib/config.dart` | `['c1']` |

Package versions in `pubspec.yaml` are pinned. Do not upgrade them.
