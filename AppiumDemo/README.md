# Maintenance Tracker – Appium (JavaScript)

End-to-end test that opens the **Maintenance Tracker** iOS app, taps **Car** → **Oil Change**, confirms the service, and sets a **future reminder** notification.

## Prerequisites

- Node.js 18+
- Xcode with iOS Simulator (iOS 26.1 runtime installed)
- Appium 2 (`npm install` in this folder installs it locally)

## One-time setup

```bash
cd AppiumDemo
npm install
npm run driver:install
```

Build the iOS app for the simulator (from the sibling project):

```bash
cd "../iOS App/MaintenanceTracker"
xcodebuild -scheme MaintenanceTracker \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  -derivedDataPath ./DerivedData \
  build
```

Rebuild after changing Swift accessibility identifiers in the iOS app.

The first run may take **several minutes** while Appium builds WebDriverAgent for your simulator. Later runs are much faster.

## Run the test

**Terminal 1** – start Appium:

```bash
cd AppiumDemo
npm run appium
```

**Terminal 2** – run the oil-change test:

```bash
cd AppiumDemo
npm run test:oil
```

## Environment variables (optional)

| Variable | Default | Purpose |
|----------|---------|---------|
| `APP_PATH` | `../iOS App/.../MaintenanceTracker.app` | Path to built `.app` |
| `IOS_DEVICE_NAME` | `iPhone 17` | Simulator name |
| `IOS_PLATFORM_VERSION` | `26.1` | iOS version |
| `APPIUM_HOST` | `127.0.0.1` | Appium server host |
| `APPIUM_PORT` | `4723` | Appium server port |
| `NO_RESET` | `false` | Set `true` to keep app data between runs |

Example:

```bash
APP_PATH="/path/to/MaintenanceTracker.app" npm run test:oil
```

## What the test does

1. Launches **Maintenance Tracker** on the simulator  
2. Taps **Car** (`category_car`)  
3. Taps **Oil Change** (`maintenance_car_oil`)  
4. Taps **Yes, I completed it** on the maintenance alert  
5. Taps **Set Reminder** on the schedule sheet  
6. Asserts the **Reminder set for …** confirmation appears  

The iOS app uses `accessibilityIdentifier` values for stable selectors; labels are used as fallbacks.

## CircleCI

CI runs the same oil-change test on macOS with JUnit + markdown reporting. See **[CIRCLECI.md](./CIRCLECI.md)** for setup, artifacts, and how to read results in the CircleCI UI.

Quick reference:

- Config: `../.circleci/config.yml` (repo root)
- CI test command: `npm run test:oil:ci`
- Reports: `reports/junit.xml`, `reports/summary.md`
