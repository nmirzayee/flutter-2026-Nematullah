# CinemaClub — a Flutter REST client

Dorm movie nights for KBTU students: pick a show from TVmaze, book a common room, and let residents RSVP so everyone sees the seats left and who brings snacks.

| ![list](docs/list.png) | ![offline](docs/offline.png) |
|---|---|

## Run it

```
flutter pub get
flutter run --dart-define=USE_FAKES=true      # no network needed
flutter run --dart-define-from-file=env/prod.json
```

Demo login: `emilys` / `emilyspass` (dummyjson.com).

Release APK (arm64): see **Releases** → v1.0.1 — install on any Android phone.

## Architecture (five lines)

- `features/<name>/` — `shows`, `screenings`, `auth_profile`: screen, ChangeNotifier, repository, per feature
- `core/api/` — ApiClient: Uri.https, 10 s timeout, sealed ApiException
- repositories behind interfaces; fakes for tests and demo mode (`USE_FAKES=true`)
- storage: shared_preferences (theme, list order), secure storage (token), file cache (TVmaze pages, searches, opened shows)
- `flutter test`: [N] tests — models, error mapping, one widget test

## Data

| Source | Used for |
|---|---|
| TVmaze `api.tvmaze.com` (public, read-only) | browse `/shows?page=n`, search `/search/shows?q=`, detail `/shows/{id}` |
| MockAPI.io (CRUD) | `/screenings`, `/rsvps` |
| dummyjson.com | `POST /auth/login` → token |

## Decisions

- **provider + ChangeNotifier, not setState** — the screening list, its detail and the Home badge read the same state; lifting it into one model per feature avoids passing callbacks three screens deep.
- **Repositories take an `http.Client`** — tests inject `MockClient`, demo mode injects fakes; no widget knows a URL.
- **The Future is a field, created in `initState`** — never in `build`, so a rebuild does not fire a second request.
- **File cache with a "stale" banner** — TVmaze is rate-limited (20 calls / 10 s); the last good page stays readable offline and the banner says how old it is.
- **Sealed `ApiException`** — `switch` over timeout / offline / 4xx / 5xx is exhaustive, so the compiler tells me when a screen forgets a case.

## Team

| Area | Owner | Reviewer |
|---|---|---|
| shows (TVmaze browse, search, detail, cache) | Nematullah Mirzayee | [classmate] |
| screenings (MockAPI CRUD, RSVPs, seats left) | Nematullah Mirzayee | [classmate] |
| auth_profile, core/, release | Nematullah Mirzayee | [classmate] |
