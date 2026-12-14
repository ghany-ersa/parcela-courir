# Parcela Courir

A Flutter app for couriers to see their assigned packages, follow each package's timeline and update its delivery status. There is no login: the courier picks their ID from a dropdown.

## Getting started

Requires Flutter 3.47.2 (Dart 3.13.2).

1. Start the placeholder API, from the project root:

   ```bash
   dart run mock_server/server.dart
   ```

2. In a second terminal, run the app in Chrome:

   ```bash
   flutter pub get
   flutter run -d chrome
   ```

3. Pick a courier at the bottom of the screen.

The app talks to `http://localhost:8080` by default. To use the shared server instead, only the URL changes:

```bash
flutter run -d chrome --dart-define=API_BASE_URL=https://shared-server.example.com
```

## Placeholder API

`mock_server/` is a small REST API for development and the demo, until the shared server is used. It needs no extra packages.

- Its data comes from `mock_server/db.json`. Edit that file to change the couriers, packages and events.
- Changes made through the app live in memory and are lost when the server restarts.
- Environment variables:
  - `PORT` sets the port (default `8080`).
  - `HOST=0.0.0.0` makes it reachable from a phone on the same network.
  - `MOCK_DELAY_MS=1500` slows every response, which is useful for showing loading states.

## Build

```bash
flutter build web --dart-define=API_BASE_URL=https://shared-server.example.com
```

The result is in `build/web`. To try it locally, start the placeholder API, then serve the folder with any static server:

```bash
python3 -m http.server 8000 --directory build/web
```

and open `http://localhost:8000`.

The API server must allow browser requests from the app's address (CORS). The placeholder API does.

## Checks

```bash
flutter analyze
flutter test
```

`flutter test` runs:
- **Unit tests:** models, `ApiClient`, the providers and the Hive repositories.
- **Contract test** (`mock_server_test.dart`): calls every endpoint of the placeholder API through the app's services.
- **Widget tests:** the main flow, the loading, error, empty and not-found states, and a layout check of every page at 360 px and 1000 px wide.

## Packages

Versions are pinned exactly. **Do not upgrade packages.**

| Package | Version | Used for |
|---|---|---|
| `go_router` | 17.5.0 | Page routes |
| `provider` | 6.1.5+1 | App state |
| `hive_ce`, `hive_ce_flutter` | 2.24.0, 2.3.4 | Local storage |
| `http` | 1.7.0 | REST calls, on web and mobile |

Import Material with `package:flutter/material.dart` only. Do not mix it with `package:material_ui`: the two libraries cannot see each other, and screens using the other one crash. This is also why `go_router` stays on 17.5.0: version 18 uses `material_ui`.

## Project structure

```
lib/
├── config.dart      API base URL
├── models/          Package, Event, PackageStatus, Courier
├── services/        HTTP calls
├── repositories/    Local storage (Hive)
├── providers/       App state
├── screens/         UI
├── router/          Page routes (go_router)
└── main.dart        Opens Hive, creates providers and the router
mock_server/         Placeholder REST API and its data
test/                Unit, contract and widget tests
```

### Layer rules

- **Services** are the only layer that calls HTTP.
- **Repositories** are the only layer that calls Hive.
- **Providers** hold state and use services and repositories.
- **Widgets** only display provider state. They never call services or repositories.

## Data models

**Package:** `id`, `trackingNo`, `recipientName`, `address`, `courierId`, `status`, `estimatedDelivery`

**Event:** `id`, `packageId`, `status`, `note`, `timestamp`, `lat`, `long`, `location`

**Courier:** `id`, `name`

**Status values** (as sent in JSON): `created`, `picked_up`, `out_for_delivery`, `delivered`, `failed`

`courierId`, `estimatedDelivery`, `note`, `lat`, `long` and `location` are optional. Dates use ISO 8601.

## API

| Endpoint | Purpose | Method |
|---|---|---|
| `GET /couriers` | Couriers for the dropdown | `CourierService.fetchCouriers` |
| `GET /packages?courierId=` | Packages assigned to a courier | `PackageService.fetchPackages` |
| `GET /packages/:id` | Package detail | `PackageService.fetchPackage` |
| `PATCH /packages/:id` | Update the status | `PackageService.updateStatus` |
| `GET /events?packageId=` | Timeline of a package | `EventService.fetchEvents` |
| `POST /events` | Add an event | `EventService.addEvent` |

`GET /couriers` is not in the assignment's endpoint list. The placeholder API provides it, and the shared server must provide it too.

Responses are plain JSON with no wrapper object. `PATCH` and `POST` return the saved object, and an unknown id returns 404.

## Page routes

Defined in `lib/router/app_router.dart`. Build locations with the helpers, for example `context.push(AppRouter.packageDetail(package.id))`. Do not use `Navigator.pushNamed`, which go_router does not support.

| Route | Page |
|---|---|
| `/` | `HomeShell` around `PackageListScreen` |
| `/packages/:id` | `PackageDetailShell` around `PackageDetailScreen` |
| `/packages/:id/events` | `PackageTimelineScreen` |
| `/packages/:id/events/new` | `AddEventScreen` |
| `/packages/:id/status` | `UpdateStatusScreen` |
| Any other address | `NotFoundScreen` |

The two shells add what the screens inside them do not have:
- loading, error, empty and not-found states
- the courier dropdown
- the offline notice
- the Timeline and Ubah status buttons on the detail page

## Offline cache

`PackageRepository` saves the last list loaded for each courier in Hive, and `CourierRepository` saves the selected courier. After a restart, the app opens on the same courier.

If the API cannot be reached, the saved list stays on screen with a notice showing when it was saved.

## To do: status rules and timeline events

Agreed on 15 Dec 2026, not built yet. Search the code for `TODO(status-rules)`.

**Status** is where the package is now. It can only move forward:

| Current status | Can change to |
|---|---|
| `created` | `picked_up` |
| `picked_up` | `out_for_delivery` |
| `out_for_delivery` | `delivered` or `failed` |
| `delivered`, `failed` | Nothing: final |

**Timeline** is the list of events, in order. An event can change the status or only record progress. For example:
1. Paket dipesan (created)
2. Diambil kurir (picked_up)
3. Sampai di Pos A, Pos B, Pos C (picked_up)
4. Menuju lokasi (out_for_delivery)
5. Diterima (delivered)

An event's status always equals the package's status at that moment: the courier writes what happened and where, and does not choose a status.

| Owner | What changes |
|---|---|
| Tech lead | `PackageStatus.nextStatuses`. `PackageProvider.updateStatus` checks the transition and adds a timeline event after each status change. The placeholder API rejects invalid transitions, and `db.json` gets realistic timelines. |
| Ridho | The status form offers only `nextStatuses` of the current status, adds a note field, and hides the form for `delivered` and `failed`. |
| Mesy | The add-event form asks for the event text (required) and location, takes the status from the package instead of a dropdown, and no longer offers `created`. The timeline shows the event text as the title, with the location and time below. |

## Known limitations

- On Android, `localhost` points to the device itself. Use `HOST=0.0.0.0` for the placeholder API and your computer's IP address in `API_BASE_URL`.
- Android blocks plain `http://` addresses unless cleartext traffic is allowed in `AndroidManifest.xml`. The submitted build is web, which is not affected.
