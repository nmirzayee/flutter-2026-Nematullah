# Stack trace of a planted crash (R38)

## How to plant it

In `lib/features/collection/models/reading_item_model.dart`, inside
`progress`, temporarily change the getter to read a value with a wrong cast:

```dart
double get progress {
  final Object pages = pagesRead;      // an int
  return (pages as double) / totalPages; // planted: `as double` on an int
}
```

Run with `flutter run --dart-define=USE_FAKES=true` and open **My shelf**.

## The trace (example - paste yours)

```text
======== Exception caught by widgets library =======================
The following _TypeError was thrown building CollectionBookCard(...):
type 'int' is not a subtype of type 'double' in type cast

#0      ReadingItemModel.progress (package:reading_tracker/features/collection/models/reading_item_model.dart:43:18)
#1      CollectionBookCard.build (package:reading_tracker/features/collection/widgets/collection_book_card.dart:44:56)
#2      StatelessElement.build (package:flutter/src/widgets/framework.dart:...)
...
```

## Annotation

| What | Value |
|---|---|
| **Message** | `type 'int' is not a subtype of type 'double' in type cast` - a `_TypeError`, so a cast, not a null. |
| **First own frame** | `#0 ReadingItemModel.progress` - the first frame with `package:reading_tracker/`; frames from `package:flutter/` are the framework calling us. |
| **File : line : column** | `lib/features/collection/models/reading_item_model.dart:43:18` - column 18 points at `as double`. |
| **Path** | `CollectionBookCard.build` (#1) called `item.progress` (#0) while the list was being built. |
| **Fix** | Numbers from JSON are read as `num` and converted with `toDouble()` / `toInt()`; never `as double` (R14). |
| **Test that catches it** | `test/features/collection/models/reading_item_model_test.dart` -> "progress is pagesRead / totalPages" goes red. |
