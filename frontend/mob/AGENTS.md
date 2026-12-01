# Flutter Feature-Based Architecture Guidelines

Whenever creating a new feature, screen, or refactoring existing modules in this Flutter project (`flutter_application_1`), strictly adhere to a **Feature-Based Folder Structure** combined with clean separation of concerns (MVC/MVVM).

## 1. Directory Structure
Organize `lib/` into `core/` (shared utilities) and `features/` (isolated business modules). Never place feature-specific files in global `models/`, `views/`, or `controllers/` folders.

```text
lib/
├── core/
│   ├── constants/       # App-wide constants, API endpoints, asset paths
│   ├── theme/           # AppTheme, colors, text styles
│   ├── utils/           # Validators, formatters, extensions, helpers
│   ├── services/        # Global services (Storage, Notifications, API Client)
│   └── widgets/         # Truly reusable UI components across multiple features
└── features/
    └── <feature_name>/  # e.g., auth, home, profile, cart (use snake_case)
        ├── models/      # Data models & JSON serialization for this feature only
        ├── views/       # Screens/Pages (e.g., <feature>_screen.dart)
        ├── widgets/     # Private/local widgets used only within this feature
        └── controllers/ # State management / business logic (ChangeNotifier / ValueNotifier)
```

## 2. Separation of Concerns (MVC / MVVM)
- **Models (`models/`)**: Pure Dart data models, immutable state classes, `fromJson` / `toJson`, and `copyWith`. Do not import Flutter UI widgets here.
- **Views (`views/`)**: Screen-level widgets (`<feature>_screen.dart`). Handle layout and listen to controllers via `ListenableBuilder` / `ValueListenableBuilder`. Keep business logic out of `build()`.
- **Widgets (`widgets/`)**: Local UI components used exclusively by the parent feature. Move a widget to `core/widgets/` only if it is reused across multiple features.
- **Controllers (`controllers/`)**: Manage feature state and business logic using `ChangeNotifier` / `ValueNotifier`. Communicate with `core/services/` and expose state to views.

## 3. Dependency & Coding Rules
- `core/` must never depend on `features/`.
- Features must remain isolated and must not import another feature's internal `widgets/` or `controllers/` directly.
- Use `package:material_ui/material_ui.dart` for Material widgets and follow `flutter_lints` (`analysis_options.yaml`).
