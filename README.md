# SmartList 🛒

**Plan • Shop • Save**

SmartList is a modern, user-friendly shopping list app built with Flutter. Organize shopping items, manage quantities, track prices, and make everyday shopping easier.

## Features

- Create multiple shopping lists (rename, duplicate, delete)
- Add, edit & delete items with quantity, unit, price per unit, category and note
- Ready-made bazaar items (আলু, বেগুন, fish, meat, grocery, fruit, dairy, household) as a simple list — tap to add, quantity stepper, manual add stays available
- Clean, minimal Material UI: plain surfaces, one accent color, no gradients or decorative backgrounds
- Price tracking with total cost calculation (BDT ৳)
- Purchased / remaining amounts and progress per list
- Mark items as purchased
- Search lists and items, filter by category
- Shopping categories
- Monthly history: pick a month, see which day how much was spent (purchased items only), tap a day for its lists/items; completed lists can be reopened anytime
- Bangla + English UI, Light / Dark / System appearance
- Offline-first: all data stored locally with Hive

## Tech Stack

Flutter, Dart, GetX, Hive, Material 3.

## Project Structure

```
lib/
  main.dart                  # entry point only (Hive init + runApp)
  app/                       # SmartListApp + AppTheme
  controllers/               # SmartListController (GetX state + CRUD)
  core/                      # category icons/colors, formatters
  models/                    # list/item models, totals, search, options
  screens/                   # home shell, lists/history, list detail, settings
  services/                  # Hive storage (box opening)
  translations/              # Bangla + English strings
  widgets/                   # cards, tiles, empty state
    dialogs/                 # confirm / list / item dialogs & forms
test/                        # totals, search, CRUD, Hive, widget tests
```

## Run

```bash
flutter pub get
flutter run
```

App ID: `com.rakib.smartlist`

Topics: flutter, dart, shopping-list, shopping-app, getx, hive, daily-use-app, productivity, mobile-app, android
