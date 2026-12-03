# 🪙 GoldMandu

A modern, fast, and offline-first **Flutter** mobile application for tracking live gold and silver prices in Nepal (NPR), performing traditional jewelry weight & price calculations, analyzing price history, and receiving real-time price change notifications.

---

## ✨ Features

### 📊 Live Market Rates & Insights
- **Live NPR Quotes**: Real-time prices for **Fine Gold (24K)**, **Tejabi Gold (22K)**, and **Silver** (per Tola and per 10 Grams).
- **Market Analytics**: Daily price differences (up/down delta and percentage changes), 7-day average, monthly high/low, and Gold-to-Silver ratio.
- **Interactive Price History Chart**: Visual trend charts with selectable metals and flexible time ranges (*1 Week, 1 Month, 3 Months, 6 Months, 1 Year, All Time*).

### 🧮 5-in-1 Gold & Finance Calculator
1. **Weight Unit Converter**: Instant conversion between traditional Nepali units (**Tola, Aana, Masha, Ratti/Lal**) and **Grams**, including traditional jewelry breakdown.
2. **Metal Price Calculator**: Calculate total valuation by weight and rate unit (Tola / 10g).
3. **Jewelry Cost Estimator**: Comprehensive jewelry pricing considering raw gold rate, custom making charges per tola, and wastage (*Jhad / Jartha*) percentage.
4. **Karat Price Matrix**: Auto-calculates rate breakdowns for **24K, 22K, 18K, 14K, and 10K** gold based on current market baseline or custom values.
5. **Gold/Silver SIP Estimator**: Compound-monthly investment calculator for systematic bullion purchasing plans over customizable time horizons.

### 🔔 Background Sync & Rate Notifications
- **Smart Background Worker**: Uses `workmanager` to periodically check for rate publications (runs every 30 minutes after 8:00 AM local time).
- **Push Notifications**: Sends local notifications via `flutter_local_notifications` as soon as new market rates are released.
- **Notification Toggle**: In-app preference switch for user-controlled notification settings.

### ⚡ Offline-First Architecture
- **Persistent Local Cache**: Caches up to **730 trading entries (~2 years)** using `SharedPreferences`.
- **Instant App Launch**: Loads cached pricing immediately on launch, maintaining full functionality even when offline.

---

## 🛠 Tech Stack & Dependencies

- **Framework**: [Flutter](https://flutter.dev/) (Dart SDK `^3.14.0`)
- **Networking**: [`http`](https://pub.dev/packages/http) for fetching GoldMandu live price feeds
- **Local Storage**: [`shared_preferences`](https://pub.dev/packages/shared_preferences) for offline caching and user preferences
- **Background Tasks**: [`workmanager`](https://pub.dev/packages/workmanager) for periodic background rate checks
- **Local Notifications**: [`flutter_local_notifications`](https://pub.dev/packages/flutter_local_notifications) for price alert notifications
- **UI Components**: [`material_ui`](https://pub.dev/packages/material_ui) with custom editorial typography and `GoldTheme` styling

---

## 📁 Project Structure

```text
lib/
├── core/
│   ├── calculator.dart     # Unit conversions, jewelry cost formulas & SIP calculations
│   └── formatters.dart     # Nepali currency formatting, digit grouping & number trim helpers
├── data/
│   └── prices_repository.dart  # Data repository with live HTTP fetching & offline caching
├── models/
│   ├── price_entry.dart    # Data model for daily metal price entries
│   └── price_summary.dart  # Market summary metrics (quotes, averages, highs/lows)
├── services/
│   ├── background_tasks.dart   # WorkManager task registration & dispatcher
│   ├── notification_service.dart # Local notification channel configuration
│   └── price_updater.dart      # Orchestrator for updates, caching & fingerprint alerts
├── theme/
│   └── gold_theme.dart     # Theme definitions, custom color scheme & Georgia typography
└── ui/
    ├── home_page.dart          # Main dashboard view (live rates, insights, history)
    ├── calculator_page.dart    # Comprehensive metal & investment calculator screen
    └── widgets/                # UI widgets (PriceCard, PriceLineChart, InsightsTable, etc.)
```

---

## 🚀 Getting Started

### Prerequisites

Ensure you have the following installed on your development system:
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (`>= 3.14.0`)
- [Android Studio](https://developer.android.com/studio) or [Xcode](https://developer.apple.com/xcode/) (for iOS builds)
- An active Android Emulator, iOS Simulator, or connected physical device

### Installation

1. **Clone the repository**:
   ```bash
   git clone https://github.com/your-username/gold_mandu.git
   cd gold_mandu
   ```

2. **Install Flutter dependencies**:
   ```bash
   flutter pub get
   ```

3. **Run the app**:
   ```bash
   flutter run
   ```

---

## 📱 Building the App

### Android
Build a release APK or Android App Bundle (AAB):
```bash
# Release APK
flutter build apk --release

# App Bundle for Google Play Store
flutter build appbundle --release
```

### iOS
Build a release iOS bundle:
```bash
flutter build ipa --release
```

---

## 📄 License

This project is private and maintained for GoldMandu.
