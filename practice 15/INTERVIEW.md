# INTERVIEW.md — Nematullah Mirzayee · CinemaClub

Each answer: **definition · where it lives in my code · one level deeper**, then stop.
File paths refer to the CinemaClub repository (Lab 2).

Legend: ☆ = took over 40 s or started with "it depends" in pair practice → rehearse again tomorrow.
✎ = wrong or vague when checked against the slides (note what was off).

> Starring is done after the timed pair rounds; the column below is left for that.

---

## Twenty questions

### 1. StatelessWidget vs StatefulWidget  ☐☆ ☐✎
A StatelessWidget is a pure description built from its constructor arguments; a StatefulWidget pairs an immutable widget with a long-lived `State` object that survives rebuilds. `ShowCard` in `features/shows/widgets/show_card.dart` is stateless, while `ScreeningFormScreen` is stateful because it owns its `TextEditingController`s and the form key. The widget itself is thrown away and recreated on every rebuild — only the `State` lives on, which is why controllers belong in the `State`, never in the widget.

### 2. The State lifecycle: initState, dispose, mounted  ☐☆ ☐✎
`initState` runs once when the State is inserted, `dispose` runs once when it is removed for good, and `mounted` tells you whether it is still in the tree. In `screening_detail_screen.dart` I create the load Future in `initState` and dispose the controllers and the stream subscription in `dispose`. Calling `setState` after an `await` when the screen was popped throws "setState() called after dispose()" — so after every `await` in a State I check `if (!mounted) return;`, or better, keep the async work in a ChangeNotifier.

### 3. What setState does  ☐☆ ☐✎
`setState` runs the callback synchronously and marks the element dirty so `build` runs again on the next frame. I use it only for screen-local UI state, like the "show password" toggle in `features/auth_profile/login_screen.dart`. It does not rebuild immediately and it does not rebuild the whole app — only that State's subtree, which is why I keep `setState` low in the tree and shared state in providers.

### 4. BuildContext  ☐☆ ☐✎
A `BuildContext` is the widget's handle to its Element — its position in the tree — used to look up ancestors like `Theme`, `Navigator` or a provider. In `screenings_screen.dart`, `context.read<ScreeningsModel>()` walks up from that position to find the model provided above `MaterialApp`. A lookup finds only ancestors, so a `showDialog` builder or a context from *above* the `Provider` cannot see the model — the classic "ProviderNotFoundException" is almost always the wrong context.

### 5. Keys  ☐☆ ☐✎
A Key tells Flutter which old element matches which new widget when a list of same-typed siblings changes. My swipe-to-delete list in `screenings_screen.dart` gives each `Dismissible` a `ValueKey(screening.id)`. Without the key, Flutter matches by position, so deleting row 2 would hand row 3's state to the widget at index 2 — and `Dismissible` asserts because the dismissed widget is still in the tree.

### 6. const constructors  ☐☆ ☐✎
A `const` widget is created once at compile time and is canonicalised — the same instance every time. I mark static pieces const, like `const EmptyState(...)` and `const SizedBox(height: 16)` across `features/`. Because the instance is identical, Flutter can short-circuit: it skips rebuilding that subtree when the parent rebuilds, which is a free performance win the linter (`prefer_const_constructors`) points out.

### 7. Future, async/await and FutureBuilder  ☐☆ ☐✎
A `Future` is a value that arrives later; `await` pauses the async function until it completes, without blocking the UI thread. `show_detail_screen.dart` assigns `_future = repo.fetchShow(id)` in `initState` and passes that field to `FutureBuilder`. If you call `repo.fetchShow()` inside `build`, every rebuild — a theme change, a keyboard opening — fires a new request and resets the spinner, so the Future must be a field.

### 8. Streams  ☐☆ ☐✎
A `Stream` is a sequence of async events over time, where a Future is exactly one. I listen to the search field through a debounced stream in `features/shows/shows_model.dart` (300 ms) so typing "bre" doesn't hit TVmaze three times. A `listen` returns a `StreamSubscription` that you must `cancel()` in `dispose` — otherwise events keep arriving after the screen is gone, which is where "setState after dispose" came from in my code.

### 9. ChangeNotifier and provider  ☐☆ ☐✎
A `ChangeNotifier` is a plain Dart class that holds state and calls `notifyListeners()` when it changes; `provider` puts it in the tree so widgets below can listen. `ScreeningsModel` in `features/screenings/screenings_model.dart` is created by a `ChangeNotifierProvider` above `MaterialApp` in `main.dart`. Under the hood provider is a convenience over `InheritedWidget`, and the model has no `BuildContext`, so I can unit-test it with a fake repository and no widgets.

### 10. watch vs read vs select  ☐☆ ☐✎
`context.watch<T>()` returns the model *and* subscribes the widget to rebuild on every notify; `context.read<T>()` returns it once without subscribing; `context.select<T, R>()` subscribes to one derived value only. In `screenings_screen.dart` I `watch` in `build`, `read` in `onPressed` and `onDismissed`, and the Home tab badge uses `select((ScreeningsModel m) => m.upcomingCount)`. `read` inside `build` is a bug (the UI never updates) and `watch` inside a callback throws — and `select` means the badge rebuilds only when the count changes, not when an RSVP's snack flag flips.

### 11. Navigation and returning a result  ☐☆ ☐✎
`Navigator.push` puts a route on a stack and returns a `Future` that completes with whatever the pushed screen `pop`s. "Plan a movie night" in `show_detail_screen.dart` pushes the screening form and awaits a `Screening?`. After that `await` the original screen may be gone, so I check `context.mounted` before using the context to show a SnackBar.

### 12. Layout: constraints go down, sizes go up  ☐☆ ☐✎
A parent passes constraints down, the child picks a size within them, and the parent positions it — a widget cannot choose its own position or exceed its constraints. In `show_detail_screen.dart` the poster sits beside the text at ≥ 600 px using `LayoutBuilder` and a `Row` with `Expanded` around the text. The yellow-black overflow stripe means a child was given unbounded or too-small space — usually a `Column` inside a `ListView` or a long `Text` in a `Row` without `Expanded`/`Flexible`.

### 13. ListView vs ListView.builder  ☐☆ ☐✎
`ListView(children: …)` builds every child up front; `ListView.builder` builds items lazily, only those near the viewport. The Shows browse list in `features/shows/shows_screen.dart` uses `.builder` with infinite scroll — when the index reaches the last loaded item, the model fetches the next TVmaze page. With a thousand shows, the plain constructor would create a thousand widgets on first frame; the builder creates about fifteen and recycles elements as you scroll.

### 14. JSON: int vs double  ☐☆ ☐✎
`jsonDecode` returns `int` for `8` and `double` for `8.5`, so a field that is "a number" can arrive as either type. TVmaze's `rating.average` is `8` for some shows and `8.5` for others, so `show.dart` reads it as `(json['rating']?['average'] as num?)?.toDouble()`. Casting `as double` works in every test that happens to use `8.5`, then crashes with "type 'int' is not a subtype of type 'double'" on the first real show rated a round number — and on Flutter web it never crashes because JS has one number type, which hides the bug.

### 15. Null safety: ?, !, late, required  ☐☆ ☐✎
Sound null safety means a type without `?` can never hold null, and the compiler proves it. `Show` in `features/shows/data/show.dart` has `runtime: int?` and `network: String?` because TVmaze omits them, while `id` and `name` are non-nullable and `required`. `!` and `late` are promises the compiler cannot check — each one is a possible runtime crash — so I use `??` defaults or `if (x case final v?)` instead, and keep `late` for controllers initialised in `initState`.

### 16. Sealed classes and switch  ☐☆ ☐✎
A `sealed` class can only be subclassed in its own library, so the compiler knows every subtype and can check a `switch` for exhaustiveness. `core/api/api_exception.dart` defines `sealed class ApiException` with `TimeoutFailure`, `OfflineFailure`, `HttpFailure(statusCode)`, and the screen state is a sealed `Loading / Failed / Empty / Loaded`. If I add a new subtype, every `switch` that misses it stops compiling — the error-handling bug is caught at build time instead of in front of a user.

### 17. HTTP: requests, timeouts and errors  ☐☆ ☐✎
The `http` package sends a request and returns a `Response` with a status code and a body; it does *not* throw on 404 or 500. `core/api/api_client.dart` builds the URL with `Uri.https`, adds `.timeout(const Duration(seconds: 10))`, and maps `SocketException`, `TimeoutException` and non-2xx codes into `ApiException`. TVmaze answers 404 after the last browse page — that is not an error but "no more pages", so the mapping lives in the repository, where that meaning is known.

### 18. Local storage: shared_preferences vs secure storage vs files  ☐☆ ☐✎
`shared_preferences` stores small key-value settings in plain text, `flutter_secure_storage` stores secrets in the Android Keystore / iOS Keychain, and a JSON file in the documents directory holds larger cached data. In CinemaClub the theme and list order go to prefs, the dummyjson token to secure storage, and TVmaze pages to `core/cache/file_cache.dart` with a `savedAt` timestamp. A token in shared_preferences is readable from a backup or a rooted phone; the cache stores the time so the UI can show "showing data from 2 h ago" instead of pretending it's fresh.

### 19. Testing: unit, widget, fakes  ☐☆ ☐✎
A unit test checks a function or class with no UI, a widget test pumps a widget in a fake environment, and an integration test drives the real app on a device. `test/` has model tests (`show_test.dart` — the int rating case), error-mapping tests with `MockClient`, and one widget test of the error-and-Retry state. Because repositories are interfaces and `ApiClient` takes an `http.Client`, a test swaps in a fake in one line — the design decision is what makes the tests cheap, not the test framework.

### 20. Debug, profile, release — and dart-define  ☐☆ ☐✎
Debug runs JIT with hot reload and asserts, profile is AOT with DevTools for measuring, and release is AOT, minified, without asserts. `flutter build apk --release --split-per-abi --dart-define-from-file=env/prod.json` produced the arm64 APK on the GitHub Release, signed with a keystore listed in `.gitignore`. Jank must be judged in profile mode, never debug; and `--dart-define` values are compile-time constants (`bool.fromEnvironment('USE_FAKES')`) — they are not secrets, because they are inside the APK.

---

## Three stories (one minute each)

### A bug — the rating that was not a double
1. **Symptom.** The Shows list worked on my emulator, but on a classmate's phone the screen went straight to the error state with "Something went wrong" after the first page.
2. **Wrong first guess.** I assumed TVmaze's rate limit — 20 calls per 10 seconds — and spent half an hour adding delays to the debounce.
3. **What found it.** I stopped guessing and printed the exception's `runtimeType` and message in the repository's `catch`: it was not a 429 at all, it was "type 'int' is not a subtype of type 'double'".
4. **The fix.** One show on page 0 had `"average": 8` instead of `8.5`; I changed `as double?` to `(as num?)?.toDouble()` and added a model test with a whole-number rating.
5. **The habit.** I never let a `catch` swallow the original error — every catch logs the real type first, and every `fromJson` test includes a whole number where a double is expected.

### A design decision — repositories take an http.Client
I made every repository receive an `http.Client` (and the screens receive the repository) through the constructor, instead of calling `http.get` directly inside the screen. The alternative was simpler on day one: fewer files, one `await http.get(...)` in `initState`. It would have cost me all the tests — no way to simulate a timeout or a 500 without the real server — and `USE_FAKES` demo mode, which is how I demoed the app on Lab 2 day when the KBTU Wi-Fi refused TVmaze.

### One thing I would do differently in Lab 2
I would write the fake repositories and the four screen states first, and build every screen against the fakes before touching the real APIs. MockAPI and TVmaze came in late, and my screening detail screen was shaped around MockAPI's quirk of returning IDs as strings — I had `int.parse` sprinkled in widgets instead of once in the model. Next project: fakes and the sealed state on day one, the real API plugged in behind the interface last.

---

## Recording notes (5 answers on my phone)
Recorded: Q[ ], Q[ ], Q[ ], Q[ ], Q[ ]
- Change 1: [ ]
- Change 2: [ ]
