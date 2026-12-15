# Parcela Courir

A Flutter app for couriers to see their assigned packages, follow each package's timeline and update its delivery status. There is no login: the courier ID comes from a fixed list (`c1`) in a dropdown.

## Getting started

Requires Flutter 3.47.2 (Dart 3.13.2).

```bash
flutter pub get
flutter run -d chrome
```

The app talks to the shared server, `https://parcela.mgm-lab.net`, and opens on courier `c1`. Courier IDs are set in `AppConfig.courierIds` in `lib/config.dart`; the server has no courier endpoint.

The shared server is used by other teams too. Status changes and new events made in the app stay there for everyone.

## Placeholder API

`mock_server/` mirrors the shared server: the same endpoints, the same packages and the same status rules, with fuller timelines. Use it to work offline or to try changes without touching shared data. It needs no extra packages.

```bash
dart run mock_server/server.dart
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8080
```

- Its data comes from `mock_server/db.json`, and changes are lost when it restarts.
- Environment variables:
  - `PORT` sets the port (default `8080`).
  - `HOST=0.0.0.0` makes it reachable from a phone on the same network.
  - `MOCK_DELAY_MS=1500` slows every response, which is useful for showing loading states.

## Build

```bash
flutter build web
```

The result is in `build/web` and uses the shared server. To try it locally, serve the folder with any static server:

```bash
python3 -m http.server 8000 --directory build/web
```

and open `http://localhost:8000`.

The API server must allow browser requests from the app's address (CORS). The shared server and the placeholder API both do.

## Checks

```bash
flutter analyze
flutter test
```

`flutter test` runs:
- **Unit tests:** models, `ApiClient`, the providers and the Hive repositories.
- **Contract test** (`mock_server_test.dart`): calls every endpoint of the placeholder API through the app's services. It does not call the shared server, so tests never change shared data.
- **Widget tests:** the main flow, the loading, error, empty and not-found states, and a layout check of every page at 360 px and 1000 px wide.

## Packages

Versions are pinned exactly. **Do not upgrade packages.**

| Package | Version | Used for |
|---|---|---|
| `go_router` | 17.5.0 | Page routes |
| `provider` | 6.1.5+1 | App state |
| `hive_ce`, `hive_ce_flutter` | 2.24.0, 2.3.4 | Local storage |
| `http` | 1.7.0 | REST calls, on web and mobile |
| `flutter_map`, `latlong2` | 8.4.0, 0.10.1 | OpenStreetMap maps |
| `geolocator` | 14.2.0 | "Gunakan lokasi saya" (GPS or the browser's location) |

Import Material with `package:flutter/material.dart` only. Do not mix it with `package:material_ui`: the two libraries cannot see each other, and screens using the other one crash. This is also why `go_router` stays on 17.5.0: version 18 uses `material_ui`.

## Project structure

```
lib/
├── config.dart      API base URL and courier IDs
├── models/          Package, Event, PackageStatus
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

**Event:** `id`, `packageId`, `status`, `note`, `location`, `lat`, `long`, `timestamp`

**Status values** (as sent in JSON): `created`, `picked_up`, `out_for_delivery`, `delivered`, `failed`

`courierId`, `estimatedDelivery`, `note`, `location`, `lat` and `long` are optional. `lat` and `long` are numbers. Dates use ISO 8601.

## API

| Endpoint | Purpose | Method |
|---|---|---|
| `GET /packages?courierId=` | Packages assigned to a courier | `PackageService.fetchPackages` |
| `GET /packages/:id` | Package detail | `PackageService.fetchPackage` |
| `PATCH /packages/:id` | Update the status | `PackageService.updateStatus` |
| `GET /events?packageId=` | Timeline of a package | `EventService.fetchEvents` |
| `POST /events` | Add an event | `EventService.addEvent` |

The shared server also offers `GET /packages?trackingNo=`, which the app does not use.

Responses are plain JSON with no wrapper object. An unknown id returns 404.

Checked against the shared server on 16 Dec 2026:
- `PATCH /packages/:id` returns the updated package.
- `POST /events` returns the saved event, keeps the event id the app sends, and stores `location`, `lat` and `long`.
- The server does not add a timeline event by itself when a status changes, so the app's own event is not a duplicate.

## Page routes

Defined in `lib/router/app_router.dart`. Build locations with the helpers, for example `context.push(AppRouter.packageDetail(package.id))`. Do not use `Navigator.pushNamed`, which go_router does not support.

| Route | Page |
|---|---|
| `/` | `HomeShell` around `PackageListScreen` |
| `/packages/:id` | `PackageDetailShell` around `PackageDetailScreen` |
| `/packages/:id/events` | `PackageTimelineScreen` |
| `/packages/:id/events/new` | `AddEventScreen`, inside `PackageGate` |
| `/packages/:id/status` | `UpdateStatusScreen` |
| Any other address | `NotFoundScreen` |

The two shells add what the screens inside them do not have:
- loading, error, empty and not-found states
- the courier dropdown
- the offline notice
- the Timeline and Ubah status buttons on the detail page

## Maps

Timeline events can carry a map point (`lat`, `long`) next to the location name.

- **Adding an event:** the form opens with the pin on the courier's current position, since events are usually added on the spot. Tap the map to move the pin, press **Hapus titik** to remove it, or **Gunakan lokasi saya** to fetch the position again. If location access is refused, the map opens on Malang without a pin and without an error message. The point is optional, and the location name is still typed.
- **Timeline:** when events have points, a map above the list shows them as numbered pins joined in time order. Tapping an event with a point centres the map on it.

Maps use OpenStreetMap through `flutter_map`: no API key or billing account. The usage policy requires the "© OpenStreetMap contributors" credit, which every map shows; do not remove it. In tests, `MapTiles.testTileProvider` replaces the network tiles with blank ones.

The browser only shares the location on `https` or `localhost` and asks the user first. Android and iOS permissions are already set in `AndroidManifest.xml` and `Info.plist`.

## Offline cache

`PackageRepository` saves the last list loaded for each courier in Hive, and `CourierRepository` saves the selected courier. After a restart, the app opens on the same courier.

If the API cannot be reached, the saved list stays on screen with a notice showing when it was saved.

## Status rules and timeline

**Status** is where the package is now. It only moves forward (`PackageStatus.nextStatuses`):

| Current status | Can change to |
|---|---|
| `created` | `picked_up` |
| `picked_up` | `out_for_delivery` |
| `out_for_delivery` | `delivered` or `failed` |
| `delivered`, `failed` | Nothing: final |

The status form offers only these choices. `PackageProvider.updateStatus` rejects any other change, and so does the placeholder API, with 409.

**Timeline** is the list of events, in order. For example:
1. Paket dipesan (created)
2. Paket diambil kurir (picked_up)
3. Sampai di Pos A, Pos B (picked_up)
4. Menuju alamat penerima (out_for_delivery)
5. Diterima langsung oleh penerima (delivered)

An event's status is always the package's status at that moment. The courier writes what happened and where, and does not choose a status.

To save typing, both forms offer ready-made texts (`PackageStatus.eventSuggestions`) as chips under the text field: the add-event form for the package's current status, and the status form for the new status picked, such as failure reasons for `failed`. In the status form, an empty note still becomes the status's default text, and the field says which. A full text, such as "Paket diambil kurir", fills the field in one tap. A text ending in "…", such as "Sampai di Pos …", fills the start and leaves the cursor at the end for the courier to finish. The courier can still edit any text.

Every status change adds an event by itself, with the courier's note or a default text such as "Paket diambil kurir", and the place it happened: the status form has the same location field and map as the add-event form, starting at the courier's current position. These are two calls: `PATCH /packages/:id`, then `POST /events`. If only the second fails, the status is saved and the form says so.

## Known limitations

- On Android, `localhost` points to the device itself. Use `HOST=0.0.0.0` for the placeholder API and your computer's IP address in `API_BASE_URL`.
- Android blocks plain `http://` addresses unless cleartext traffic is allowed in `AndroidManifest.xml`. The submitted build is web, which is not affected.
