# Flutter Starter Template

A clean, reusable Flutter project setup — copy and go every time.

---

## Folder Structure

```
lib/
├── main.dart                         ← Entry point
└── core/
    ├── constants/
    │   └── app_constants.dart        ← Colors, spacing, strings, config
    ├── theme/
    │   └── app_theme.dart            ← Light/dark theme setup
    ├── utils/
    │   └── app_utils.dart            ← Format, responsive, snackbar, dialog, nav helpers
    └── widgets/
        └── app_widgets.dart          ← AppButton, AppTextField, AppCard, AppBadge, etc.
```

---

## How to reuse in a new project

1. Copy the `lib/core/` folder into your new project
2. Copy `pubspec.yaml` and adjust the `name:` and dependencies
3. In `app_constants.dart`, update:
   - `AppStrings.appName`
   - `AppStrings.tagline`
   - `AppConfig.baseUrl`
   - `AppColors.primary` (if different brand color)
4. In `main.dart`, replace the home widget with your `SplashScreen`
5. Run `flutter pub get`

---

## What's included

### AppColors
All color tokens — primary, neutrals, semantic (success/error/warning/info), backgrounds.

### AppTextSize / AppSpacing / AppRadius
Consistent sizing constants so you never hardcode `16.0` or `8.0` randomly.

### AppStrings
Centralized text — app name, buttons, labels. Change once, reflects everywhere.

### AppConfig
Base URL and API config. Swap per project.

### AppTheme
Full Material 3 theme wired up — AppBar, ElevatedButton, OutlinedButton, InputDecoration, Card, Snackbar, Divider, TextTheme.

### AppFormat
- `AppFormat.currency(amount)` → ₱1,250.00
- `AppFormat.date(date)` → Jan 15, 2026
- `AppFormat.time(date)` → 9:41 AM

### AppResponsive
- `AppResponsive.isMobile(context)`
- `AppResponsive.isTablet(context)`
- `AppResponsive.isDesktop(context)`
- `AppResponsive.value(context, mobile: ..., tablet: ..., desktop: ...)`

### AppSnackbar
- `AppSnackbar.show(context, 'message')`
- `AppSnackbar.error(context, 'error message')`
- `AppSnackbar.success(context, 'success message')`

### AppNav
- `AppNav.push(context, YourScreen())`
- `AppNav.pushReplacement(context, YourScreen())`
- `AppNav.pushAndClearStack(context, YourScreen())`
- `AppNav.pop(context)`

### AppDialog
- `AppDialog.confirm(context, title: '...', message: '...')`

### Widgets
- `AppButton` — with loading state, icon, outlined variant
- `AppTextField` — with label, validation, prefix/suffix
- `AppCard` — tappable card with consistent border
- `AppBadge` — status pill
- `AppLoading` — centered spinner
- `AppEmptyState` — empty state with icon, title, action button

---

## Recommended packages (already in pubspec.yaml)

| Package | Purpose |
|---|---|
| flutter_riverpod | State management |
| go_router | Navigation |
| sqflite | Local SQLite database |
| dio | HTTP client |
| shared_preferences | Key-value storage |
| gap | Spacing widget |
| intl | Date/number formatting |
| cached_network_image | Image caching |
| logger | Debug logging |
| equatable | Value equality |
