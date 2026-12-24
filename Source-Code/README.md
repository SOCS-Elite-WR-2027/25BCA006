# Nursery Plant Count

Offline-first Flutter mobile application for plant nurseries (**Agriculture — Nursery Plant Count**) to track live sapling stock by variety across propagation additions, customer sales, and physical count adjustments.

## Key Features

- **Live Dashboard:** Remaining stock, variety count, total additions, total sales, low-stock alerts, quick actions, and light/dark theme toggle.
- **Variety Management:** Add, edit, delete, search, filter (`Low stock`, `Ready for sale`, `Healthy`, `Needs attention`), and sort plant varieties.
- **Stock Movements:** Record **Propagation Additions**, **Customer Sales** (with oversell protection so stock never goes negative), and **Physical Count** adjustments with a live `Current → Remaining` preview.
- **Reports & Movement Ledger:** Visual stock distribution by variety, summary totals, and a filterable chronological transaction ledger.
- **Offline Persistence:** Local JSON persistence via `shared_preferences` (plus an in-memory storage adapter for tests).

## Run

```powershell
cd Source-Code
flutter pub get
flutter run
```

## Verify

```powershell
cd Source-Code
flutter analyze
flutter test
```

## Folder Structure

- `lib/screens/` — `MainShell`, `DashboardScreen`, `PlantsScreen`, `CountScreen`, `ReportsScreen`
- `lib/widgets/` — `SummaryCard`, `PlantTile`, `PlantFormSheet`, `StockEntrySheet`, `TransactionTile`
- `lib/models/` — `Plant` and `CountEntry` with JSON serialization
- `lib/services/` — `NurseryRepository` and offline `NurseryStorage` adapters
- `lib/providers/` — `NurseryProvider` and `NurseryScope`
- `lib/theme/` — Material 3 light and dark botanical themes
- `lib/utils/` — `Formatters`
- `test/` — unit tests (`nursery_provider_test.dart`) and widget tests (`app_test.dart`)
