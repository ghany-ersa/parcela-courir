# Parcela Courir: architecture, task division and report

Status on 16 Dec 2026: every feature and technical requirement is built, tested and merged into `main`. Two items remain: recording the demo video, and submitting it with this report.

For how to run the app, see [README.md](README.md).

## 1. What the app does

A web app (Flutter) for a courier with no login:

- Pick the courier from a dropdown (`c1`) and see the packages assigned to them.
- Open a package to see its address and details, and its timeline with a route map.
- Change the status with a note and the place it happened: `created → picked_up → out_for_delivery → delivered / failed`.
- Add timeline events such as "Sampai di Pos A", with a location name and a map point.
- Keep working with the last loaded list when the server cannot be reached.

## 2. Architecture

### Layers

```mermaid
flowchart TB
  subgraph UI["Screens and widgets: display only"]
    shells["Shells: HomeShell, PackageDetailShell, PackageGate, NotFoundScreen"]
    screens["Team screens: list, detail, timeline, add event, update status"]
  end
  subgraph State["Providers (ChangeNotifier): hold state"]
    cp[CourierProvider]
    pp[PackageProvider]
    dp[PackageDetailProvider]
    ep[EventProvider]
  end
  subgraph Data["Data access"]
    svc["Services: PackageService, EventService (HTTP through ApiClient)"]
    loc["LocationService (GPS or browser location)"]
    repo["Repositories: PackageRepository, CourierRepository"]
  end
  api[("REST API: parcela.mgm-lab.net")]
  hive[("Hive CE: device storage")]
  UI --> State
  State --> svc
  State --> loc
  State --> repo
  svc --> api
  repo --> hive
  screens -.->|"one exception, see section 7"| svc
```

| Layer | Rule | Classes |
|---|---|---|
| Services | Only layer that calls HTTP | `ApiClient`, `PackageService`, `EventService` |
| Device | Only layer that reads the location | `LocationService` |
| Repositories | Only layer that calls Hive | `PackageRepository`, `CourierRepository` |
| Providers | Hold state; use services and repositories | `CourierProvider`, `PackageProvider`, `PackageDetailProvider`, `EventProvider` |
| Widgets | Display provider state | `lib/screens/` |

`ApiClient` uses `package:http`, so the same code runs on web and mobile. Its errors carry a message that is safe to show, such as "Tidak dapat terhubung ke server", and keep the URL and server reply for logs only.

### Folders

```
lib/
├── config.dart        API address and courier IDs
├── models/            Package, Event, PackageStatus (status rules, suggestions)
├── services/          ApiClient, PackageService, EventService, LocationService
├── repositories/      PackageRepository, CourierRepository (Hive)
├── providers/         Courier, Package, PackageDetail and Event providers
├── router/            go_router routes
├── screens/           Team screens, shells, widgets/ (states, maps, chips)
└── main.dart          Opens Hive, creates the providers and the router
mock_server/           Placeholder REST API that mirrors the shared server
test/                  Unit, contract and widget tests
```

### Routes

| Route | Page |
|---|---|
| `/` | `HomeShell` around `PackageListScreen` |
| `/packages/:id` | `PackageDetailShell` around `PackageDetailScreen` |
| `/packages/:id/events` | `PackageTimelineScreen` |
| `/packages/:id/events/new` | `AddEventScreen`, inside `PackageGate` |
| `/packages/:id/status` | `UpdateStatusScreen` |
| Any other address | `NotFoundScreen` (error page) |

The shells add what the team screens do not have themselves: the loading, error, empty and not-found states, the courier dropdown, the offline notice, and the Timeline and Ubah status buttons.

### Data model and API

**Package:** `id`, `trackingNo`, `recipientName`, `address`, `courierId`, `status`, `estimatedDelivery`

**Event:** `id`, `packageId`, `status`, `note`, `location`, `lat`, `long`, `timestamp`

| Endpoint | Used for |
|---|---|
| `GET /packages?courierId=` | List of the courier's packages |
| `GET /packages/:id` | Detail page |
| `GET /events?packageId=` | Timeline and route map |
| `PATCH /packages/:id` | Status change |
| `POST /events` | Timeline event: added by the courier, or created by every status change |

Checked on the shared server:
- `PATCH` returns the updated package.
- `POST /events` keeps the event id the app sends, and stores `location`, `lat` and `long`.
- The server does not add events by itself.

### Status rules and timeline

A status only moves forward: `created → picked_up → out_for_delivery → delivered` or `failed`. `delivered` and `failed` are final. The rule lives in `PackageStatus.nextStatuses` and is enforced in three places:
- the status form only offers the allowed statuses;
- `PackageProvider.updateStatus` rejects any other change;
- the placeholder API answers 409.

An event's status is always the package's status at that moment. The courier writes what happened and where, using suggestion chips such as "Sampai di Pos …" to type less. A status change works like this:

```mermaid
sequenceDiagram
  participant F as UpdateStatusScreen
  participant P as PackageProvider
  participant S as PackageService
  participant R as PackageRepository
  participant E as EventService
  F->>P: updateStatus(id, status, note, location, position)
  P->>P: check nextStatuses
  P->>S: PATCH /packages/:id
  S-->>P: updated package
  P->>R: save the list (Hive)
  P->>E: POST /events (note or default text, location, lat/long)
  E-->>P: saved event
  P-->>F: done: close the form, show the result
```

If the `POST` fails after the `PATCH` succeeds, the status stays saved and the form says the timeline note may be missing.

### Offline storage

`PackageRepository` saves the last list loaded for each courier in Hive, and `CourierRepository` saves the selected courier. On start, the saved list shows at once while the app reloads from the API. If the API fails, the saved list stays with a notice showing when it was saved, and the detail page falls back to it.

### Maps

Maps use OpenStreetMap through `flutter_map`, with no API key or billing account.
- **Both forms** (add event and status change) open with a pin on the courier's current position. The courier can tap the map to move it, clear it, or fetch the position again.
- **The timeline** shows the events that have a point as numbered pins, joined in time order. Events at the same spot share one pin, such as "1–2".

### Key decisions

| Decision | Reason |
|---|---|
| `package:flutter/material.dart` everywhere, not `material_ui` | Mixing the two crashed screens with "No MaterialLocalizations found" |
| go_router 17.5.0, not 18.x | 18.x depends on `material_ui` |
| Exact package versions, no upgrades | Assignment rule. Added: go_router, provider, hive_ce, http, flutter_map, latlong2, geolocator |
| Static courier list (`c1`) | The shared server has no courier endpoint |
| OpenStreetMap instead of Google Maps | Google needs an API key and a billing account, even within its free tier |
| Placeholder API in `mock_server/` | Offline work and tests without changing shared data |

## 3. Task division

Each team member owned one part of the app. The tech lead set up the shared layers the screens build on, connected the screens to them, and owned the work outside the screens.

| Member | Area | Delivered | Pull requests |
|---|---|---|---|
| Doni | Package list and detail | List screen with search by tracking number or recipient, status filter chips with counts, a delivery overview (totals and completion), package cards and an empty state. Detail screen with the tracking card, recipient, address, estimated delivery and package information. | #4 |
| Mesy (Masayu Pratitis) | Timeline | Timeline screen: events in time order with status icons, event text, location and time, refresh, loading, error and empty states. Add-event form: required event text, location field, status taken from the package. Event model with location, timeline routing. | #5, #10 |
| Ridho Akbar Fadillah | Status update | Update status form: current status, only the allowed next statuses, optional note, final-status message, saving and error states, retry. Indonesian status labels, the first version of saving a status in `PackageProvider`. Widget tests for the form (10 tests). Android build fix. | #6, #9 |
| Ghany Abdillah Ersa | Tech lead: foundation and integration | **Foundation:** models, services, repositories, providers, go_router and error page. **Data:** shared-server integration, Hive cache, offline notice, placeholder API. **Integration:** page states, courier dropdown, status rules and automatic timeline events, maps and location, suggestion chips. **Quality:** tests, web build, documentation, fixing broken merges. | #2, #3, #7, #8, `fix/status-timeline-shared-api` |

## 4. Git workflow

The team worked in one GitHub repository, `ghany-ersa/parcela-courir`, with all four members as collaborators. `main` was the shared branch, and every change reached it through a pull request from its own branch.

### How a change reached `main`

1. Create a branch from `main` for the task, named after the member or the topic (`feature/doni`, `feature/ridho-status-rules`, `fix/main-build-and-tests`).
2. Commit and push on that branch.
3. Open a pull request to `main`.
4. If `main` has moved, merge `main` into the branch and resolve the conflicts there.
5. A member, usually the tech lead, merges the pull request with a merge commit.

### Pull requests

| PR | Branch | Author | Merged by | Content |
|---|---|---|---|---|
| #2, #3 | `edit-readme` | Ghany | Ghany, Ridho | README |
| #4 | `feature/doni` | Doni | Ridho | Package list and detail screens |
| #5 | `list-package` | Mesy | Ghany | Timeline and add-event form |
| #6 | `feature/ridho-update-status` | Ridho | Ghany | Update status form, Android build fix |
| #7 | `fix/main-build-and-tests` | Ghany | Ghany | Repaired broken merges, first tests |
| #8 | `feature/tech-lead-core` | Ghany | Ridho | Providers, go_router, Hive cache, page states, placeholder API |
| #9 | `feature/ridho-status-rules` | Ridho | Ghany | Status transitions, notes, status form tests |
| #10 | `list-package` | Mesy | Ghany | Event location, timeline refactor |
| — | `fix/status-timeline-shared-api` | Ghany | — | Shared server, status rules and timeline events, maps, suggestion chips |

PR #1 was closed without merging. No review comments are recorded on the pull requests: the member who merged decided. The tech lead merged six pull requests and Ridho three, including the tech lead's own #8.

### Conventions

- **Commit messages:** 16 of the 26 commits outside merges use a type prefix: `feat` (10), `test` (2), and one each of `fix`, `docs`, `chore` and `refactor`. The other 10 are plain sentences in English or Indonesian.
- **Merging:** GitHub merge commits ("Merge pull request #N"), so each pull request stays visible in the history.
- **Conflicts:** resolved on the feature branch by merging `main` into it: twice on `list-package` by the tech lead and once by Mesy.

### What went wrong, and what fixed it

| When | What happened | Fix |
|---|---|---|
| After #5 and #6 | Conflict leftovers in the router and the home screen stopped `main` from compiling. The timeline crashed because two Material libraries were mixed. | #7 repaired the merges, used one Material library, and added the first tests |
| After #9 and #10 | The forms called shared code that did not exist yet (`nextStatuses`, `updateStatus` with a note), and the Event model dropped fields a test still used. `main` did not compile. | `fix/status-timeline-shared-api` added the shared code and updated the tests |

Both times, the cause was the same: the repository has no automated checks and no branch protection, so a pull request could be merged without running `flutter analyze` and `flutter test`. For future work:
- add a GitHub Actions workflow that runs both commands on every pull request;
- protect `main` so a pull request needs a passing run and one approval before it is merged.

## 5. Report

### Features

| Feature | Result | Where |
|---|---|---|
| Packages of a fixed courier, picked from a dropdown, no login | Done | `HomeShell`, `CourierProvider`, `PackageListScreen` |
| Detail with address and event timeline | Done | `PackageDetailShell`, `PackageDetailScreen`, `PackageTimelineScreen` |
| Change status with a note (picked up, out for delivery, delivered, failed) | Done, also with location and map point | `UpdateStatusScreen`, `PackageProvider.updateStatus` |
| Hive cache of the last list, shown with a notice when the API fails | Done | `PackageRepository`, `OfflineBanner` |
| Loading, error, empty and not-found states | Done | `widgets/state_views.dart`, shells, `PackageGate`, `NotFoundScreen` |
| Maps and location on timeline events | Done | `widgets/maps/`, `LocationService` |

### Technical requirements

| Topic | Minimum | Result |
|---|---|---|
| Provider | 2 ChangeNotifier classes | 4: `CourierProvider`, `PackageProvider`, `PackageDetailProvider`, `EventProvider` |
| go_router | 3 routes, one with a path parameter, one error page | 5 routes with `:id`, plus `NotFoundScreen` as error page |
| Responsive UI | No overflow at 360 and 1000 px | Every page checked at both widths in tests with the real Roboto font, and in Chrome |
| REST API | Every endpoint the app uses | All five endpoints, each through a service |
| Hive CE | One persistent feature behind a repository | Two: the package cache (`PackageRepository`) and the selected courier (`CourierRepository`) |
| Tests | 2 unit tests and 1 widget test | 86 passing: 38 unit, 7 contract, 41 widget |
| Build | One working web or APK build | `flutter build web`, served outside the IDE and opened in Chrome |

The 86 tests break down as follows:
- **Unit tests:** models, `ApiClient`, the providers, and Hive persistence across a close and reopen.
- **Contract tests:** call every endpoint of the placeholder API over HTTP through the app's own services.
- **Widget tests:** cover the full flow, every page state, both forms with the map and the suggestion chips, and the layout of every page at both widths. They include Ridho's 10 tests for the status form.

### Definition of Done

| Item | Status | Evidence |
|---|---|---|
| Real data from the server in the list and detail screens | Met | The list uses `GET /packages?courierId=c1`, and the detail page `GET /packages/:id`, on the shared server. Checked in Chrome. |
| Working routes | Met | go_router routes and error page, covered by widget tests |
| A clear commit history | Met | Every change reached `main` through a pull request, one branch per member or task, with merge commits that keep each pull request visible. See section 4, including the two times `main` broke. |
| The main feature works end to end | Met | Status change with note and location runs `PATCH` and then `POST /events`. Covered by tests, and done once on the shared server. |
| Data survives an app restart | Met | Hive test closes and reopens storage. In Chrome, after a reload with the API stopped, the same courier and list came back with the offline notice. |
| The layout works at both widths | Met | 14 layout tests (7 pages × 2 widths) plus the status form with chips at both widths; screenshots at 360 and 1000 px |
| Tests pass | Met | `flutter analyze`: no issues. `flutter test`: 86 of 86 pass. |
| A build runs outside the IDE | Met | `flutter build web`, served with `python3 -m http.server`, opened in Chrome |
| The app works against the shared server | Met | Reads checked in Chrome. Writes checked once: one status change and two events on package PCL0003. |
| Demo video and report submitted | To do | This document is the report. The demo video is not recorded yet. |

## 6. Before submission

1. Record the demo video from the web build. Start the placeholder API with `MOCK_DELAY_MS=1500` to show loading states, and stop it to show the offline notice.
2. Submit the video with this report.

## 7. Known limitations

- **One layer exception:** `PackageTimelineScreen` still calls `EventService.fetchEvents` directly instead of going through a provider.
- **Timeline offline:** timeline events are not cached. Offline, the package list and detail still show, but the timeline shows an error.
- **Shared server rules unverified:** whether the shared server itself rejects invalid status changes is not known; the app blocks them before sending.
- **Couriers:** the courier list is fixed in `lib/config.dart`, because the server has no courier endpoint.
- **APK not built:** location permissions for Android and iOS are set, but only the web build was built and tested.
- **Shared data changed by testing:** package PCL0003 is now `out_for_delivery`, with two extra events ("Paket sedang diantar ke alamat tujuan" and "Sampai di dekat alamat penerima").
