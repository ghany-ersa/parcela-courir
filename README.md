# Parcela Courir

A Flutter app for couriers to see their assigned packages, follow each package's timeline and update its delivery status.

> **Status:** early development. The architecture, models, API services and router are in place. Most screens and local storage are not built yet.

## Getting started


Requires Flutter 3.47.2 (Dart 3.13.2) or a compatible version.

```bash
flutter pub get
flutter run \
  --dart-define=API_BASE_URL=https://your-api.example.com \
  --dart-define=COURIER_ID=your-courier-id
```

Without these two values the app starts, but it cannot load packages.

Check the code with:

```bash
flutter analyze
```

Package versions are pinned by the starter repository. **Do not upgrade packages.**

## Project structure

```
lib/
├── config.dart      App constants and --dart-define values
├── models/          Package, Event, PackageStatus
├── services/        HTTP calls
├── repositories/    Local storage (Hive)
├── providers/       App state
├── screens/         UI
├── router/          Page routes
└── main.dart        Creates dependencies and starts the app
```

### Layer rules

- **Services** are the only layer that calls HTTP.
- **Repositories** are the only layer that calls Hive.
- **Providers** hold state and use services and repositories.
- **Widgets** only display provider state. They never call services or repositories.

## Data models

**Package:** `id`, `trackingNo`, `recipientName`, `address`, `courierId`, `status`, `estimatedDelivery`

**Event:** `id`, `packageId`, `status`, `note`, `timestamp`, `lat`, `long`, `location`

**Status values** (as sent in JSON): `created`, `picked_up`, `out_for_delivery`, `delivered`, `failed`

`courierId`, `estimatedDelivery`, `note`, `lat`, `long` and `location` are optional. Dates use ISO 8601.

## API

| Endpoint | Purpose | Method |
|---|---|---|
| `GET /packages?courierId=` | Packages assigned to a courier | `PackageService.fetchPackages` |
| `GET /packages/:id` | Package detail | `PackageService.fetchPackage` |
| `PATCH /packages/:id` | Update the status | `PackageService.updateStatus` |
| `GET /events?packageId=` | Timeline of a package | `EventService.fetchEvents` |
| `POST /events` | Add an event | `EventService.addEvent` |

The services expect plain JSON responses (no wrapper object), and `PATCH` and `POST` should return the saved object.

## Page routes

Defined in `lib/router/app_router.dart`.

| Route | Screen | Status |
|---|---|---|
| `/` | `HomeScreen` | Active |
| `/packages/:id` | `PackageDetailScreen` | To do |
| `/packages/:id/events` | `PackageTimelineScreen` | To do |
| `/packages/:id/events/new` | `AddEventScreen` | To do |
| `/packages/:id/status` | `UpdateStatusScreen` | To do |

To add one of the pending screens:

1. Create it in `lib/screens/` with the class name above and a `packageId` parameter.
2. Uncomment its import and route in `app_router.dart`.
3. Navigate with the path helpers, for example `Navigator.pushNamed(context, AppRouter.packageDetail(package.id))`.

## Remaining work

- Build the four pending screens and link the package list to the detail screen.
- Replace the in-memory cache in `PackageRepository` with Hive.
- Add a provider and repository for events.
- Add tests.

## Known limitations

- `ApiClient` uses `dart:io`, so API calls do not work on web.
- Cached packages are lost when the app closes.
