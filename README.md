# WINN — Self betterment tool (Iphone 15 and older)

**WINN** is an OLED-black pixel-aesthetic iPhone app built around **losing fat without a home scale first** and **IB school execution second**, powered by native iOS Taptic Engine haptics, Lock Screen notifications, and a Gemini 2.5 Flash coach.

---

## Project Structure

- `ios/` — Native SwiftUI source code (`iOS 17+`), `Silkscreen` pixel fonts, 1024×1024 pixel app icon, and `project.yml` (XcodeGen).
- `.github/workflows/build-ipa.yml` — Cloud macOS GitHub Actions pipeline that builds an unsigned `Winn.ipa` automatically.
- `preview/` — Local Vite + React iPhone 14 web preview (`npm run dev` on port `5173`).
- `WINN_SPEC.md` — Product specification.

---

## How to Build & Sideload onto Your iPhone 14 (from Windows)

### 1. Push to GitHub to Compile `Winn.ipa`
1. Create a new repository on GitHub (public or private) — e.g. `winn-ios`.
2. In PowerShell inside `C:\Users\mridu\Downloads\School\General\Projects\Winn`:
   ```powershell
   git init
   git branch -M main
   git add .
   git commit -m "Initial Winn iOS build"
   git remote add origin https://github.com/YOUR_USERNAME/winn-ios.git
   git push -u origin main
   ```
3. Open your repo on GitHub $\rightarrow$ **Actions** tab $\rightarrow$ wait ~2–3 minutes for **Build Winn iOS (.ipa)** to finish green.
4. Scroll to **Artifacts** at the bottom of the run and download **`Winn-iOS-ipa`** (unzip it to get `Winn.ipa`).

### 2. Sideload `Winn.ipa` onto iPhone 14
- **Easiest PC method (Sideloadly):**
  1. Install **Sideloadly** + iTunes (non-Microsoft Store version) on Windows and plug in your iPhone 14 via USB.
  2. Drag `Winn.ipa` into Sideloadly, enter your Apple ID, and click **Start**.
  3. On iPhone: **Settings $\rightarrow$ General $\rightarrow$ VPN & Device Management $\rightarrow$ Trust** your Apple ID.
  4. Enable **Developer Mode** if prompted (**Settings $\rightarrow$ Privacy & Security $\rightarrow$ Developer Mode**).
- **Auto-refresh method (SideStore):** Once you have SideStore installed on your iPhone, you can install `Winn.ipa` directly from Files and refresh it over Wi-Fi every 7 days without plugging into your PC.

### 3. First Launch Setup inside Winn
1. Tap the **⚙ Gear** icon in the top-right corner.
2. Tap **ENABLE LOCK SCREEN ALERTS**, set your AM/PM times, and tap **TEST LOCK PUSH (FIRES IN 3S)** then lock your iPhone 14 to test Lock Screen delivery.
3. Paste your **Gemini API key** (stored encrypted in your iPhone's Keychain) to activate live `gemini-2.5-flash` coaching on the **COACH** tab.
