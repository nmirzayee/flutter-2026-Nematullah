# TEAM.md - Reading Tracker (Lab 2)

> Each of us commits with the identity below
> (`git config user.name` / `git config user.email`), so `git shortlog -sn`
> shows both of us. Change the logins/emails here if you use other ones.

| | Name | GitHub | Email used in commits |
|---|---|---|---|
| A | Mirzayee Nematullah | `@nmirzayee` | `n_mirzayee@kbtu.kz` |
| B | Alizada Tamana | `@tamana-alizada` | `t_alizada@kbtu.kz` |

**Backend.** Catalogue: Open Library, `https://openlibrary.org` (read-only,
public). Collection: MockAPI, resource `books`, base URL
`https://6b12d25c346a7b14ea756c1d.mockapi.io/api/v1/books`
(full CRUD; 201 on create, 200 on delete). Sign-in: dummyjson
`https://dummyjson.com/auth/login` (real JWT; demo account `emilys` /
`emilyspass`). Hosts are set in `env/*.json` and read only by
`lib/core/env.dart`.

**App demo accounts.** With `USE_FAKES=true`: `nematullah` / `Nematullah2026`
and `tamana` / `Tamana2026`. With the real dummyjson server: `emilys` /
`emilyspass` (Nematullah) and `michaelw` / `michaelwpass` (Tamana).

## 1. Owners

Split chosen: **by feature**. A (Nematullah) owns the catalogue and
`core/api`; B (Tamana) owns the collection, auth and `core/storage`. Settings, home and the release are
shared, with one owner each so somebody answers for them.

| Folder | Owner | Reviewer |
|---|---|---|
| `lib/core/api/` | Mirzayee Nematullah | Alizada Tamana |
| `lib/core/env.dart`, `lib/core/config/` | Mirzayee Nematullah | Alizada Tamana |
| `lib/core/storage/` | Alizada Tamana | Mirzayee Nematullah |
| `lib/core/widgets/` | Alizada Tamana | Mirzayee Nematullah |
| `lib/features/catalogue/` (models, data, state, screens, widgets) | Mirzayee Nematullah | Alizada Tamana |
| `lib/features/collection/` (models, data, state, screens, widgets) | Alizada Tamana | Mirzayee Nematullah |
| `lib/features/auth/` | Alizada Tamana | Mirzayee Nematullah |
| `lib/features/settings/` | Mirzayee Nematullah | Alizada Tamana |
| `lib/features/home/` | Alizada Tamana | Mirzayee Nematullah |
| `lib/main.dart` (composition root) | Mirzayee Nematullah | Alizada Tamana |
| `test/core/` | Mirzayee Nematullah | Alizada Tamana |
| `test/features/catalogue/` | Mirzayee Nematullah | Alizada Tamana |
| `test/features/collection/` | Alizada Tamana | Mirzayee Nematullah |
| `test/features/auth/`, `test/features/settings/` | Alizada Tamana | Mirzayee Nematullah |
| `android/`, `ios/`, release, signing, `env/` | Mirzayee Nematullah | Alizada Tamana |
| `docs/`, README.md, CHANGELOG.md | Alizada Tamana | Mirzayee Nematullah |

Each person owns one feature end-to-end (Nematullah: catalogue - model, repository,
ChangeNotifier, screens, tests; Tamana: collection - the same) and at least one
shared area (Nematullah: core/api + release; Tamana: core/storage + docs).

## 2. Workflow

- One branch per change: `feature/<name>` (e.g. `feature/offline-cache`,
  `feature/item-form`).
- Every change reaches `main` through a pull request. The **other** person
  reviews it; the **author** merges after approval.
- Every PR that changed something gets at least one review comment.
- `main` is protected: no direct pushes (GitHub -> Settings -> Branches ->
  "Require a pull request before merging").
- Before opening a PR: `flutter analyze`, `dart format .`,
  `flutter test`, `sh tool/check_layers.sh` - all clean.

## 3. Contributions

Paste the output of `git shortlog -sn` here on the day of the defence.
Neither name may be below 35 %.

```text
<paste git shortlog -sn here>
```

## 4. Decisions

1. ApiClient is the only class that imports `package:http` and reads the
   token; repositories pass `authenticated: true` and never see it. - Mirzayee Nematullah
2. `ApiException` is sealed with six subclasses, so every screen's switch
   is exhaustive and a new subclass will not compile until it is handled. - Mirzayee Nematullah
3. The catalogue cache is a JSON file per query in the application
   documents directory, returned only on `NoConnectionException`, with a
   `savedAt` timestamp shown in the stale banner. - Mirzayee Nematullah
4. The detail screen creates its own `BookDetailsNotifier`, so popping
   during a load disposes it and the late answer is ignored (R12). - Mirzayee Nematullah
5. The shelf status is an enum (`ReadingStatus`) rather than a string, so
   switches over it are exhaustive and an unknown server value becomes
   `BadResponseException`. - Alizada Tamana
6. `CollectionNotifier` keeps `isLoading` (list) and `isMutating`
   (create/update/delete) apart, so saving one item does not blank the list,
   and a second tap while saving is ignored. - Alizada Tamana
7. A book cannot be added twice: `containsBook` is checked before any
   request, and the detail button is disabled through `select`. - Alizada Tamana
8. The token lives only in `flutter_secure_storage`; settings in
   `shared_preferences`; the profile photo is copied to the documents
   directory and only its path is stored. - Alizada Tamana
9. Sign-in uses dummyjson's real `/auth/login`, so the login screen shows a
   real server error ("Invalid credentials"). - Alizada Tamana
10. `lib/core/env.dart` is the only file with `fromEnvironment`;
    `--dart-define-from-file=env/prod.json` builds the release. - Mirzayee Nematullah
11. The release keystore was generated by Mirzayee Nematullah; it and
    `android/key.properties` are never committed and are shared between us
    privately. - Mirzayee Nematullah
12. On the web the profile photo is stored as a data: URL (there is no
    documents directory); on phones it is a file. - Mirzayee Nematullah
