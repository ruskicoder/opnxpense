# SmartCart

Quản lý chi tiêu thông minh — a project, order, and payment management app for procurement and expense tracking across multiple projects.

Built with Flutter. Local-only (SQLite), no backend required.

## Features

- **Dashboard** — budget overview, spent vs remaining, disputed amounts, active projects
- **Project Management** — create/edit/delete projects with budgets, timelines, and member roles
- **Order Management** — full order lifecycle (not started → processing → shipping → completed), VAT/shipping/discount calculations
- **Order Items** — line-item tracking with auto total recalculation
- **Payment Tracking** — multiple payment methods (bank transfer, cash, eWallet), auto-sync with order payment status
- **Invoice Images** — upload invoice photos (stored as base64)
- **Notifications** — in-app + local push notifications on order/payment updates
- **Analytics** — charts and reports on spending patterns
- **Dark Mode** — Material 3 dark theme throughout
- **Bilingual** — Vietnamese (vi_VN) and English (en_US)

## Requirements

- Flutter SDK ^3.11.1
- Dart SDK ^3.11.1
- Android SDK (Android Studio or command line)
- iOS: Xcode (macOS only)

## Setup & Installation

```bash
# 1. Clone the repository
git clone <repo-url>
cd SmartCart-main

# 2. Install dependencies
flutter pub get

# 3. Run the app (Android)
flutter run

# 4. Run the app (iOS — macOS required)
flutter run -d ios

# 5. Build APK (Android)
flutter build apk

# 6. Build iOS archive (macOS only)
flutter build ios
```

> **Note:** The project includes a `google-services.json` for Firebase. If you are not using Firebase Cloud Messaging, you can ignore it. The current code only uses `flutter_local_notifications` (local-only), not remote push.

## Project Structure

```
lib/
├── main.dart                          # App entry point, global controller, theme
├── controllers/
│   ├── project_controller.dart        # Main controller (ChangeNotifier)
│   ├── project_controller_base.dart   # Abstract base with shared state/methods
│   └── mixins/
│       ├── project_mixin.dart         # Project CRUD
│       ├── order_mixin.dart           # Order CRUD + financial calculations
│       ├── item_mixin.dart            # OrderItem CRUD
│       └── payment_mixin.dart         # Payment CRUD + status sync
├── models/
│   ├── project_models.dart            # Project, Order, OrderItem, Payment + enums
│   └── notification_models.dart       # AppNotification model
├── services/
│   ├── sqlite_service.dart            # SQLite database (singleton)
│   └── notification_service.dart      # Local notification service (singleton)
├── utils/
│   ├── currency_formatter.dart        # VND currency input formatter
│   ├── status_helpers.dart            # Status display names + valid transitions
│   └── ui_helpers.dart                # Shared UI helpers
└── views/
    ├── main_navigation.dart           # Bottom navigation (5 tabs)
    ├── screens/
    │   ├── splash_screen.dart         # Animated splash
    │   ├── dashboard/
    │   ├── orders/                    # CRUD screens for orders
    │   ├── projects/                  # CRUD screens for projects
    │   ├── notifications/
    │   ├── reports/                   # Analytics & charts
    │   └── profile/
    └── widgets/                       # Reusable UI components
```

## Usage

1. **Create a Project** — Tap the green `+` button in the bottom nav, fill in name, budget, dates, and type
2. **Add Orders** — Open a project, tap to create orders with supplier info, items, and costs
3. **Manage Order Items** — Add individual line items (goods) with quantities and unit prices; totals auto-calculate
4. **Track Payments** — Record payments against orders via bank transfer, cash, or eWallet; payment status auto-syncs
5. **Monitor Dashboard** — View budget health, ongoing orders, and flagged transactions
6. **Analytics** — Review spending breakdowns and failed orders in the Reports tab

## Data Flow

```
Project → Orders → OrderItems (line items)
                → Payments (transactions)
                  ↳ Payment status auto-syncs to Order.paymentStatus
```

All data is persisted locally via SQLite. No internet connection required (base64-encoded invoice images are stored in the database).

## Tests

```bash
flutter test
```

> Note: The default widget test is the Flutter scaffold smoke test. The project currently has minimal test coverage.

## License

Private project.
