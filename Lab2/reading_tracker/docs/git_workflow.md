# Git workflow (R1-R3) - step by step

Each of us commits **from our own computer, under our own name**, and every
change reaches `main` through a pull request that the other one reviews.

## Once - Mirzayee Nematullah (repository owner)

```powershell
git config --global user.name  "Mirzayee Nematullah"
git config --global user.email "n_mirzayee@kbtu.kz"

cd reading_tracker
git init -b main
git add .gitignore README.md TEAM.md pubspec.yaml pubspec.lock analysis_options.yaml
git commit -m "add project skeleton, team file and lint rules"

git remote add origin https://github.com/nmirzayee/reading_tracker.git
git push -u origin main
```

On GitHub: Settings -> Collaborators -> add `tamana-alizada`;
Settings -> Branches -> protect `main` ("Require a pull request before
merging", 1 approval).

Check that the secrets are NOT going to be committed:

```powershell
git check-ignore -v android/key.properties android/app/upload-keystore.jks
```

## Once - Alizada Tamana

```powershell
git config --global user.name  "Alizada Tamana"
git config --global user.email "t_alizada@kbtu.kz"
git clone https://github.com/nmirzayee/reading_tracker.git
```

Copy `android/key.properties` and `android/app/upload-keystore.jks` from
Nematullah (privately - Telegram/USB, never GitHub).

## For every change (both of us)

```powershell
git switch main
git pull
git switch -c feature/<short-name>       # e.g. feature/offline-cache
# ... edit, then:
powershell -ExecutionPolicy Bypass -File tool\check.ps1
git add <files>
git commit -m "add offline cache for catalogue search"   # name the change
git push -u origin feature/<short-name>
gh pr create --fill                       # or open the PR on github.com
```

The other person opens the PR, leaves at least one comment, approves; the
author merges. Never `fix`, `wip`, `final` as a commit message (R3).

## Suggested order of PRs (owner in brackets)

Each person brings in their own folders from TEAM.md, one PR at a time, and
reads every line before committing it - the defence asks you to change this
code without help.

| # | Branch | Files | Owner |
|---|---|---|---|
| 1 | feature/api-client | `lib/core/api/`, `lib/core/env.dart`, `env/`, `test/core/` | Nematullah |
| 2 | feature/secure-storage | `lib/core/storage/`, `lib/core/widgets/` | Tamana |
| 3 | feature/catalogue-models | `lib/features/catalogue/models/`, model tests | Nematullah |
| 4 | feature/collection-models | `lib/features/collection/models/`, model tests | Tamana |
| 5 | feature/catalogue-repository | `catalogue/data/`, data tests | Nematullah |
| 6 | feature/collection-repository | `collection/data/`, data tests | Tamana |
| 7 | feature/catalogue-screens | `catalogue/state/`, `screens/`, `widgets/`, tests | Nematullah |
| 8 | feature/collection-screens | `collection/state/`, `screens/`, `widgets/`, tests | Tamana |
| 9 | feature/auth | `lib/features/auth/`, `test/features/auth/` | Tamana |
| 10 | feature/home | `lib/features/home/` | Tamana |
| 11 | feature/settings | `lib/features/settings/`, settings tests | Nematullah |
| 12 | feature/composition-root | `lib/main.dart`, `tool/` | Nematullah |
| 13 | feature/release-config | `android/`, `ios/`, CHANGELOG | Nematullah |
| 14 | feature/docs | `docs/`, README | Tamana |

Then `git shortlog -sn` - paste it into TEAM.md section 3.
