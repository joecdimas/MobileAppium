# CircleCI – Car oil change E2E

CircleCI runs `tests/car-oil-change.test.js` on a **macOS** executor (Xcode + iOS Simulator + Appium).

## Repository layout

The pipeline config lives at the **monorepo root**:

```text
.circleci/config.yml          ← workflow definition
AppiumDemo/                   ← Appium tests + CI scripts
iOS App/MaintenanceTracker/   ← Xcode project (built on CI)
```

If your Git root is only `AppiumDemo`, copy `.circleci` to that repo root and set `IOS_PROJECT` to the path of the iOS project in your layout.

## What runs on each push

| Step | Action |
|------|--------|
| Detect simulator | Picks iPhone 17 / 16 and iOS runtime on the runner |
| Boot simulator | `simctl boot` + wait for ready |
| Build app | `xcodebuild` → `MaintenanceTracker.app` |
| Install deps | `npm ci`, XCUITest driver |
| Start Appium | Background server on port `4723` |
| Run test | `npm run test:oil:ci` → JUnit XML |
| Summarize | `scripts/ci-write-summary.js` → markdown report |

## Viewing results

After a pipeline finishes in CircleCI:

1. **Tests** tab – parsed from `AppiumDemo/reports/junit.xml` (pass/fail, duration).
2. **Artifacts** → `test-reports/` – download `junit.xml` and **`summary.md`** (readable scenario + status table).
3. **Artifacts** → `appium-logs/` – `appium.log` when troubleshooting.

Example summary (`reports/summary.md`):

```markdown
| Status | **PASSED** |
| Tests | 1 |
| Failures | 0 |
...
```

## Local parity

```bash
cd AppiumDemo
npm install
npm run test:oil:ci
node scripts/ci-write-summary.js
cat reports/summary.md
```

## Configuration

| Variable | Set by | Purpose |
|----------|--------|---------|
| `IOS_DEVICE_NAME` | `ci-detect-simulator.sh` | Simulator name for xcodebuild / Appium |
| `IOS_PLATFORM_VERSION` | `ci-detect-simulator.sh` | iOS version capability |
| `APP_PATH` | CircleCI job | Built `.app` path |

Executor: `macos` / `xcode: 26.4.0` / `resource_class: m4pro.medium` (paid macOS minutes).

## Enable on CircleCI

1. Push this repo to GitHub/Bitbucket.
2. [circleci.com](https://circleci.com) → **Add project** → select the repo.
3. Use the existing `.circleci/config.yml` (no setup wizard config needed).
4. Ensure **macOS plan** / credits are available for `m4pro.medium`.

First successful runs may take **15–25 minutes** while WebDriverAgent builds; later runs are faster.
