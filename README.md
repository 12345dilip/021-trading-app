# 021 Trading App (Flutter)

A Flutter trading-app assignment demonstrating mock live market prices, watchlists, Buy/Sell order execution, holdings, and order history. The app uses a local mock market feed and local persistence; it does not connect to a real broker or execute real trades.

# Project Repository

-GitHub: https://github.com/12345dilip/021-trading-app

# Walkthrough Video

-Demo Video: https://drive.google.com/file/d/1nJX8r0xb0qWKdX2Chdmj5FYjLJ2-LE2I/view?usp=sharing

## Features

- **Watchlists:** Create, rename, and delete watchlists; add/remove stocks; reorder stocks; persist watchlists locally.
- **Live market prices:** Mock price feed for 10 stocks with LTP, absolute change, percentage change, and price-direction feedback. Tick rate can be changed in the Market screen.
- **Buy/Sell:** Market Buy and Sell flows with quantity validation, latest mock LTP at submission, projected order value, wallet/holding validation, and order confirmation.
- **Holdings:** Quantity, average cost, current LTP, current value, unrealized P&L, portfolio summary, and sorting.
- **Order history:** Locally persisted Buy/Sell order records.
- **Persistence:** Uses SharedPreferences for local app data. Data is stored on the device and is not synced to a server.

## Supported mock stocks

`RELIANCE`, `TCS`, `INFY`, `HDFCBANK`, `ICICIBANK`, `SBIN`, `ITC`, `LT`, `BHARTIARTL`, `AXISBANK`.

## Requirements

- Flutter SDK compatible with the Dart SDK constraint in `pubspec.yaml` (`^3.10.4`).
- Android Studio / Xcode or another Flutter-supported target environment.

Check your installation:

```bash
flutter doctor -v
```

## Run locally

Clone the public repository (replace the URL with your actual GitHub repository URL):

```bash
git clone https://github.com/<your-github-username>/<your-repository-name>.git
cd <your-repository-name>
flutter pub get
flutter run
```

The project is intended to run without backend credentials or additional environment configuration.

## Quality checks

Run these commands before submission:

```bash
dart format lib test
flutter analyze
flutter test
```

For a release-mode smoke test:

```bash
flutter run --release
```

## Suggested walkthrough video

Record a short screen capture showing these flows:

1. Launch the app and open the Market screen; show the 10 stocks and change the mock tick rate.
2. Show prices changing and the green/red price feedback.
3. Create a watchlist, add multiple stocks, reorder/remove a stock, and show that the watchlist remains after restarting the app.
4. Open a stock's Buy/Sell ticket, demonstrate a successful Buy, and show the updated wallet and holding.
5. Demonstrate validation (for example, an invalid quantity or insufficient balance/holdings).
6. Sell part or all of a holding and show the updated holdings and order history.
7. Show the Holdings screen, portfolio summary, sorting options, and empty state if practical.

Do not show real account credentials or personal information in the recording.

## Notes / limitations

- Market data is simulated and is for demonstration only. Prices are not live exchange quotes.
- Buy/Sell operations are simulated locally. No real orders, payments, or brokerage transactions are made.
- App data is stored locally using SharedPreferences. Clearing app data or uninstalling may remove locally stored data.
- Performance at high tick rates should be checked on a physical device/emulator before submission.

## Assignment submission checklist

- [*] Push the complete source to a **public** GitHub repository.
- [*] Confirm the repository includes `lib/`, `test/`, `pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml`, and this `README.md`.
- [*] Confirm a fresh clone can run with `flutter pub get && flutter run`.
- [*] Run `flutter analyze` and `flutter test`; include the latest results in your submission notes if requested.
- [*] Record and attach the walkthrough video.
- [*] Share the GitHub repository URL and walkthrough video URL with the assignment contact.

# Final Submission Links

# GitHub Repository:

- https://github.com/12345dilip/021-trading-app

# Walkthrough Video:

- https://drive.google.com/file/d/1nJX8r0xb0qWKdX2Chdmj5FYjLJ2-LE2I/view?usp=sharing

