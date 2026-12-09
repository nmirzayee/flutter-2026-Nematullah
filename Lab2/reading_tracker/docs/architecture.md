# Reading Tracker - Architecture

## Layers

```text
Screen / widget  --watch / read-->  ChangeNotifier (state/)
ChangeNotifier   --calls-------->  Repository interface (data/)
Http...Repository --uses-------->  ApiClient (core/api)  --https-->  server
Fake...Repository                  (no network; USE_FAKES=true and tests)
Errors come back up as one sealed ApiException.
```

* `core/api` - `ApiClient` (Uri.https, one timeout, `_send`, `_check`,
  `_decode`, Bearer header, debug logging) and the sealed `ApiException`
  with six subclasses (one per file, as `part`s).
* `core/storage` - `SecureStore` interface; `FlutterSecureStore` for the app,
  `InMemorySecureStore` for tests.
* `core/widgets` - the four list states (`LoadingView`, `ErrorView`,
  `EmptyView`, chosen by `AsyncStateView`), `BookCover`, `SubmitButton`.
* `core/env.dart` - the only `fromEnvironment` in lib/.
* `features/<name>/` - `models/`, `data/`, `state/`, `screens/`, `widgets/`.
* `main.dart` - the composition root: picks Http... or Fake... repositories,
  reads settings and the token before `runApp`.

## Resources

| Resource | Interface | Real | Fake |
|---|---|---|---|
| Catalogue (Open Library) | `OpenLibraryRepository` | `HttpOpenLibraryRepository` + `FileCatalogueCache` | `FakeOpenLibraryRepository` |
| Shelf (MockAPI `/api/v1/books`) | `CollectionRepository` | `HttpCollectionRepository` | `FakeCollectionRepository` |
| Sign-in (dummyjson) | `AuthRepository` | `HttpAuthRepository` | `FakeAuthRepository` |

## Storage

| What | Where | Why |
|---|---|---|
| Token | flutter_secure_storage | secret |
| Dark mode, default filter, photo path | shared_preferences | small, not secret, read before runApp |
| Catalogue cache, profile photo file | application documents directory | files that must survive a restart |

## Tree

```text
lib/
├── core/
│   ├── api/
│   │   ├── api_client.dart
│   │   ├── api_exception.dart
│   │   ├── bad_response_exception.dart
│   │   ├── client_request_exception.dart
│   │   ├── no_connection_exception.dart
│   │   ├── not_found_exception.dart
│   │   ├── server_exception.dart
│   │   ├── socket_exception.dart
│   │   ├── socket_exception_io.dart
│   │   ├── socket_exception_stub.dart
│   │   └── unauthorized_exception.dart
│   ├── config/
│   │   └── app_routes.dart
│   ├── storage/
│   │   ├── flutter_secure_store.dart
│   │   ├── in_memory_secure_store.dart
│   │   └── secure_store.dart
│   ├── widgets/
│   │   ├── async_state_view.dart
│   │   ├── book_cover.dart
│   │   ├── empty_view.dart
│   │   ├── error_view.dart
│   │   ├── loading_view.dart
│   │   └── submit_button.dart
│   └── env.dart
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   ├── auth_repository.dart
│   │   │   ├── fake_auth_repository.dart
│   │   │   └── http_auth_repository.dart
│   │   ├── screens/
│   │   │   └── login_screen.dart
│   │   ├── state/
│   │   │   └── auth_notifier.dart
│   │   └── widgets/
│   │       └── login_header.dart
│   ├── catalogue/
│   │   ├── data/
│   │   │   ├── catalogue_cache.dart
│   │   │   ├── fake_open_library_repository.dart
│   │   │   ├── file_catalogue_cache.dart
│   │   │   ├── http_open_library_repository.dart
│   │   │   ├── memory_catalogue_cache.dart
│   │   │   └── open_library_repository.dart
│   │   ├── models/
│   │   │   ├── book_description_model.dart
│   │   │   ├── catalogue_book_details_model.dart
│   │   │   ├── catalogue_book_model.dart
│   │   │   └── catalogue_search_result.dart
│   │   ├── screens/
│   │   │   ├── book_details_screen.dart
│   │   │   └── catalogue_screen.dart
│   │   ├── state/
│   │   │   ├── book_details_notifier.dart
│   │   │   └── catalogue_notifier.dart
│   │   └── widgets/
│   │       ├── add_to_shelf_button.dart
│   │       ├── book_details_body.dart
│   │       ├── book_details_view.dart
│   │       ├── catalogue_book_card.dart
│   │       ├── catalogue_results.dart
│   │       ├── catalogue_search_field.dart
│   │       ├── info_row.dart
│   │       ├── open_in_browser_button.dart
│   │       └── stale_banner.dart
│   ├── collection/
│   │   ├── data/
│   │   │   ├── collection_repository.dart
│   │   │   ├── fake_collection_repository.dart
│   │   │   └── http_collection_repository.dart
│   │   ├── models/
│   │   │   ├── reading_item_model.dart
│   │   │   └── reading_status.dart
│   │   ├── screens/
│   │   │   ├── collection_screen.dart
│   │   │   └── item_form_screen.dart
│   │   ├── state/
│   │   │   ├── collection_notifier.dart
│   │   │   └── item_form_validators.dart
│   │   └── widgets/
│   │       ├── collection_book_card.dart
│   │       ├── collection_list.dart
│   │       ├── confirm_delete_dialog.dart
│   │       ├── discard_changes_dialog.dart
│   │       ├── item_actions_menu.dart
│   │       └── status_filter_bar.dart
│   ├── home/
│   │   ├── screens/
│   │   │   └── home_screen.dart
│   │   └── widgets/
│   │       └── collection_count_badge.dart
│   └── settings/
│       ├── data/
│       │   ├── file_profile_photo_store.dart
│       │   └── profile_photo_store.dart
│       ├── screens/
│       │   ├── about_screen.dart
│       │   ├── camera_permission.dart
│       │   └── settings_screen.dart
│       ├── state/
│       │   └── settings_notifier.dart
│       └── widgets/
│           ├── about_details.dart
│           ├── contact_tile.dart
│           ├── filter_choice_dialog.dart
│           ├── permission_settings_dialog.dart
│           ├── photo_source_sheet.dart
│           ├── profile_header.dart
│           └── sign_out_dialog.dart
└── main.dart
```

`test/` mirrors this tree.
