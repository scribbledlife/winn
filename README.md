<div align="center">
  <img src="ios/Winn/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png" width="88" alt="WINN Pixel App Icon" />
  <h1>WINN — Self-Betterment Tool (iPhone 15 &amp; Older)</h1>
  <p><strong>No-scale fat loss first. Deep academic focus second.</strong><br/>An OLED-black, pixel-aesthetic native iOS app &amp; interactive web prototype built with SwiftUI, Gemini 2.5 Flash, and automated macOS CI/CD.</p>

  <p>
    <a href="https://github.com/scribbledlife/winn/actions/workflows/build-ipa.yml">
      <img src="https://github.com/scribbledlife/winn/actions/workflows/build-ipa.yml/badge.svg" alt="Build Winn iOS (.ipa)" />
    </a>
    <img src="https://img.shields.io/badge/iOS-17.0%2B-000000?style=flat&labelColor=111111&color=00FF66" alt="iOS 17+" />
    <img src="https://img.shields.io/badge/SwiftUI-5.9-000000?style=flat&labelColor=111111&color=FFFFFF" alt="SwiftUI" />
    <img src="https://img.shields.io/badge/Gemini-2.5%20Flash-000000?style=flat&labelColor=111111&color=FFB800" alt="Gemini 2.5 Flash" />
    <img src="https://img.shields.io/badge/License-MIT-000000?style=flat&labelColor=111111&color=787878" alt="MIT License" />
  </p>
</div>

---

## Why WINN?

Most fitness and study trackers fail for two reasons: they rely on bloated RPG gimmicks or require daily weigh-ins and tedious calorie math. **WINN** strips both away into a fast, high-contrast daily execution tool:

- **Zero-Scale Fat-Loss Engine (`TODAY`):** Replaces scale dependency with a **Daily Deficit Execution Score** (`0–100%`) across 3 simple nutrition non-negotiables + standalone movement bursts. Hitting `≥75%` locks your **Cut Streak**, visualized in a 14-day interactive pixel matrix alongside optional clothing-fit and occasional scale check-ins.
- **Controlled Focus & Break Gate (`FOCUS`):** Distraction-free `25m / 45m / 60m` study blocks tagged by subject, paired with a **Break Bank** wallet that optionally requires a 5-minute movement burst before unlocking break minutes.
- **Context-Aware AI Coach (`COACH`):** Integrates directly with the **Gemini 2.5 Flash** API, injecting live user telemetry (cut streak, daily rules hit, movement minutes, and fit checks) while storing the user's API key encrypted in the **iOS Keychain**.

---

## Engineering Highlights

| Layer | Implementation |
| --- | --- |
| **Native UI & Design System** | Pure `#000000` OLED SwiftUI interface, bundled `Silkscreen` pixel typography, custom `Canvas`-drawn `16×16` pixel icons, and hardware-style corner ticks (`ios/Winn/Theme/`). |
| **State & Wall-Clock Timers** | `@Observable` persistence (`WinnStore`) with local-timezone midnight rollover and `Date`-anchored timers that recover accurately after background suspension or screen lock. |
| **Taptic Engine & Audio** | `UIImpactFeedbackGenerator` & `UINotificationFeedbackGenerator` paired with subtle system feedback (`HapticsManager.swift`). |
| **Lock Screen Notifications** | Local `UNUserNotificationCenter` daily habit reminders and timer-completion alerts that fire even when the app is closed (`NotificationManager.swift`). |
| **Security** | API keys never touch plaintext `UserDefaults`—persisted via Apple's `Security` framework (`KeychainService.swift`). |
| **Cross-Platform Workflow** | Developed on Windows with a 1:1 **React + Vite** interactive iPhone 14 preview (`preview/`), generated via **XcodeGen** (`ios/project.yml`), and compiled/packaged into `Winn.ipa` via **GitHub Actions (`macos-latest`)**. |

---

## Quick Start

### 1. Download & Sideload the iOS App (`Winn.ipa`)
1. Download `Winn.ipa` from the **[Latest Release](https://github.com/scribbledlife/winn/releases)** (or from the **Artifacts** section of the latest green **[GitHub Actions run](https://github.com/scribbledlife/winn/actions/workflows/build-ipa.yml)**).
2. Sideload onto your iPhone using **Sideloadly**, **AltStore**, or **SideStore** (trust your Apple ID under *Settings $\rightarrow$ General $\rightarrow$ VPN & Device Management* and enable *Developer Mode* if prompted).
3. Inside **Winn $\rightarrow$ ⚙ Settings**, grant Lock Screen notification permissions and optionally paste a Gemini API key to activate live AI coaching.

### 2. Run the Interactive Browser Preview
Want to preview the UI, simulated Taptic monitor, and Lock Screen notification banner locally without Xcode?

```bash
git clone https://github.com/scribbledlife/winn.git
cd winn/preview
npm install
npm run dev
```

Open `http://localhost:5173/` in your browser (automatically switches between an iPhone 14 desktop frame and full-screen mobile layout).

### 3. Build Native Xcode Project from Source (macOS)

```bash
brew install xcodegen
cd winn/ios
xcodegen generate
open Winn.xcodeproj
```

---

## Repository Structure

```text
winn/
├── .github/workflows/
│   └── build-ipa.yml        # Automated macOS XcodeGen + xcodebuild .ipa pipeline
├── ios/
│   ├── project.yml          # XcodeGen project specification (iOS 17.0+)
│   └── Winn/
│       ├── App/             # WinnApp & UNUserNotificationCenterDelegate
│       ├── Models/          # @Observable WinnStore, persistence & timer sync
│       ├── Services/        # GeminiService, KeychainService, HapticsManager, NotificationManager
│       ├── Theme/           # OLED pixel theme, button styles & Canvas pixel icons
│       ├── Views/           # TodayView, FocusView, CoachView, SheetsView, ContentView
│       └── Resources/       # Bundled Silkscreen fonts & Asset Catalog (AppIcon, LaunchBlack)
├── preview/                 # 1:1 React + Vite interactive iPhone 14 web prototype
├── WINN_SPEC.md             # Product & architecture specification
└── LICENSE                  # MIT License
```

---

## License

Released under the [MIT License](LICENSE).
