# Warm-ups — Practice 15

Three 20-minute live-coding warm-ups, each a self-contained Flutter project.
Each `lib/main.dart` opens with the plan said out loud in the first two minutes.

| Folder | Task | Tests |
|---|---|---|
| `warmup1_counter` | ChangeNotifier counter, second screen with the same count, a button on each; provider above MaterialApp, watch in build, read in onPressed | model + widget test across both screens |
| `warmup2_list` | list from a fake repository that fails on demand; sealed state, one switch with loading / error + Retry / empty / data; model takes the repository in its constructor | fail → retry → data, empty, widget Retry |
| `warmup3_form` | two fields, validators as plain functions, controllers created once and disposed, Form + GlobalKey<FormState> | unit tests for the rules |

Run any of them:

```
cd warmup2_list
flutter create . --platforms=android,ios   # adds the platform folders once
flutter pub get
flutter test
flutter run
```
