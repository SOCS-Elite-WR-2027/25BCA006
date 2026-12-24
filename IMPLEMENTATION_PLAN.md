# Implementation Plan — Nursery Plant Count

## 1. Goal
Build an offline-first Flutter mobile application for **Agriculture — Nursery Plant Count** that gives plant nurseries a simple, reliable way to track live sapling counts by variety across propagation additions, customer sales, and physical stock counts.

- **Statement:** Track plant quantities by variety — add varieties with opening quantities, record propagation additions and customer sales, and show live remaining stock.
- **Outcome:** Eliminates inventory inaccuracies in plant nurseries by maintaining an accurate, persistent, variety-wise stock ledger across every addition and sale.

## 2. Screens & Bottom Navigation
Bottom navigation (`NavigationBar`, 4 destinations):
1. **Home** (`DashboardScreen`) — Live summary KPIs (Total Stock, Varieties, Total Added, Total Sold, Low Stock), quick actions (Add Variety, Record Addition, Record Sale), low-stock alerts, and remaining stock overview.
2. **Plants** (`PlantsScreen`) — Searchable, filterable, sortable directory of all plant varieties with add/edit/delete actions and tap-to-update stock.
3. **Count** (`CountScreen`) — Stock movement form supporting **Propagation Addition**, **Customer Sale** (with oversell protection), and **Physical Count** adjustment, plus a live `Current -> Remaining` stock preview.
4. **Reports** (`ReportsScreen`) — Inventory breakdown by variety (visual stock bars), net movement totals (Added vs. Sold vs. Remaining), and filterable transaction history ledger.

Supporting modal sheets:
- `PlantFormSheet` — Add or edit a plant variety (name, category, greenhouse/bed location, opening quantity, low-stock threshold, status).
- `StockEntrySheet` — Record a quick addition, sale, or physical count directly from any plant tile.

## 3. Data Model & Offline-First Persistence
- **`Plant`**: `id`, `name`, `category`, `location`, `quantity`, `lowStockThreshold`, `status` (`healthy`, `needsAttention`, `readyForSale`), `updatedAt`, JSON serialization.
- **`CountEntry`**: `id`, `plantId`, `plantName`, `type` (`opening`, `addition`, `sale`, `adjustment`), `delta`, `previousQuantity`, `resultingQuantity`, `note`, `recordedAt`, JSON serialization.
- **Storage**: `NurseryStorage` abstraction backed by `SharedPreferences` (`shared_preferences`) for offline persistence on Android, iOS, and Web, plus `InMemoryNurseryStorage` for deterministic unit and widget tests.

## 4. Theme & Folder Structure
- **Theme:** Material 3 light and dark themes (`AppTheme.light`, `AppTheme.dark`) with a botanical green primary palette, clear amber/coral low-stock and sale accents, and an in-app theme mode toggle.
- **Structure (`Source-Code/lib/`):**
  - `main.dart` — app entry point
  - `app.dart` — `NurseryApp` root widget and `NurseryScope` wiring
  - `models/` — `plant.dart`, `count_entry.dart`
  - `services/` — `nursery_repository.dart`
  - `providers/` — `nursery_provider.dart`
  - `theme/` — `app_theme.dart`
  - `utils/` — `formatters.dart`
  - `widgets/` — `summary_card.dart`, `plant_tile.dart`, `plant_form_sheet.dart`, `stock_entry_sheet.dart`, `transaction_tile.dart`
  - `screens/` — `main_shell.dart`, `dashboard_screen.dart`, `plants_screen.dart`, `count_screen.dart`, `reports_screen.dart`

## 5. Milestones

| Milestone | Delivers | Screenshot |
|---|---|---|
| **M1 — Foundation & Models** | Fixed `NurseryProvider` (`late final` bug), enhanced `Plant` and `CountEntry` models, `Formatters`, offline-first `NurseryRepository` | `01-baseline.png` (pending Flutter SDK) |
| **M2 — Dashboard & Theme** | Material 3 light/dark theme toggle, live KPI grid, quick actions, low-stock alerts | `02-dashboard.png` (pending Flutter SDK) |
| **M3 — Variety Management** | Search, status/stock filters, sorting, `PlantFormSheet` (add/edit), delete confirmation | `03-plants-crud.png` (pending Flutter SDK) |
| **M4 — Additions & Sales Engine** | `CountScreen` + `StockEntrySheet` for additions, sales (no negative stock), physical counts, live stock preview | `04-stock-movements.png` (pending Flutter SDK) |
| **M5 — Reports & History** | Net totals banner, variety stock bars, filterable movement ledger | `05-reports.png` (pending Flutter SDK) |
| **M6 — Tests & Verification** | Unit tests (`nursery_provider_test.dart`) and widget tests (`app_test.dart`) covering full CRUD and stock flows | `06-final.png` (pending Flutter SDK) |

## 6. Verification Plan
At each milestone (once Flutter SDK is bootstrapped and on `PATH`):
- `flutter pub get`
- `flutter analyze` (expect 0 errors)
- `flutter test` (all unit and widget tests passing)
- Capture Chrome preview screenshot into `assets/screenshots/NN-short-name.png`

Release artifacts (once Android SDK and JDK 17+ are installed):
- `flutter build apk --release` -> `apk/nursery_plant_count-1.0.0.apk`
- `flutter build appbundle --release` -> `apk/nursery_plant_count-1.0.0.aab`

## 7. Risks & Open Questions
- **Flutter SDK cache incomplete:** `C:\src\flutter\bin\cache` currently only contains `flutter.bat.lock` (Dart SDK missing). `flutter analyze`, `flutter test`, screenshots, and builds cannot execute until the Flutter SDK finishes bootstrapping and is added to `PATH`.
- **Android SDK & JDK missing:** No Android SDK/ADB installed and system Java is `jdk1.7.0_51`; release APK/AAB builds require JDK 17+ and Android SDK.
- **Git remote target:** `origin` currently points to `https://github.com/SOCS-Elite-WR-2027/Common-Template` (shared template). Confirm the target GitHub repository URL before pushing.
- **Keylogger status:** `setup/keylogger/Windows/klog.exe` is not built/running (needs MSVC build tools).
