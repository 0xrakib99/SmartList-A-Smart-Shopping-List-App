# SmartList — Project Rules

- Real, useful app: no demo/fake data, no dead buttons, validated forms, working CRUD.
- Offline-first with Hive persistence; Bangla (default) + English; prices in BDT (৳).
- Money logic (totals, purchased, remaining) must have hand-computed fixture tests.
- Every feature lives in exactly one place; no duplicate controls or labels.
- Run `flutter analyze` (No issues) and full `flutter test` before every release build.
- Never install to Rakib's phone; emulator `emulator-5554` only. Rakib installs APKs himself.
- Keep `lib/` separated by folder (app/controllers/core/models/screens/services/translations/widgets); `lib/main.dart` is entry point only, never put UI in it.
- Clean the project `build/` folder after builds; PC disk space is tight.
- Preset bazaar catalog lives in `lib/models/preset_item.dart`; tap-add must not duplicate a row (increase quantity), and manual add must always remain available.
- Simple, professional UI: plain Material surfaces and list rows, one accent color; no gradients, decorative illustrations/backgrounds, colorful tiles or selectable background themes.
- Preset bazaar products are shown as a vertical list, never a grid. Settings contains only language and Light/Dark (no System).
- Monthly history counts purchased items only (quantity × price) by purchasedAt date; old purchased items without purchasedAt migrate from list completedAt, else item createdAt. Fixture tests must cover month boundaries and unpurchased exclusion.
