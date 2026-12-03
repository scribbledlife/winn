# Project Spec: WINN (Native iOS / SwiftUI — iPhone 15 & Older)

## 1. Overview
**WINN** is a minimalist, OLED-black pixel-aesthetic iPhone app built to prioritize **sustainable fat loss without needing a home scale** first, and **focused study execution** second—with zero RPG gimmicks, no XP/levels, and no bloated calorie-counting spreadsheets.

- **Target Users:** Students and builders on **iPhone (iPhone 15 & older)** without a scale at home.
- **Primary Priority:** Losing fat consistently via daily execution of 3 simple protein/snack/hydration rules, quick bedroom/walk movement bursts, and weekly fit/waist check-ins (with optional scale logs when available).
- **Secondary Priority:** Structured deep-work study blocks with controlled Break Bank time so studying and fat loss reinforce each other.
- **AI Coach:** Direct **Gemini API** integration fed with live cut-streak telemetry, daily habit compliance, weekly fit checks, and study load.

---

## 2. Aesthetic & Interaction Direction
- **Device Target:** iPhone 15 & older (`390×844` pt portrait layout, standard Notch/Dynamic Island safe areas, native Lock Screen notifications).
- **Palette:** Pure `#000000` OLED Black canvas, `#080808` / `#111111` surface cards, `1px` `#222222` crisp borders (`0px` corners), `#FFFFFF` primary text, `#787878` muted labels.
- **Accents:**
  - `#00FF66` (Pixel Green): Cut streak momentum, 75%+ daily execution, completed rules.
  - `#FFB800` (Amber): Active study/movement timers, gentle warning nudges.
  - `#FF3B30` (Signal Red): Destructive/reset actions.
- **Typography:** Crisp geometric pixel display (`Silkscreen`) for wordmark, streak figures, and countdowns + technical tabular monospace (`JetBrains Mono`) for telemetry, checklists, and AI chat.
- **Haptics (Native iOS):** `UIImpactFeedbackGenerator` & `UINotificationFeedbackGenerator` on rule toggles, check-in steppers, timer start/finish, and tab switches.
- **Notifications (Native iOS):** `UNUserNotificationCenter` local scheduled reminders (morning habit check, timer complete, break over, evening rule lock-in).

---

## 3. Core Architecture (3 Tabs)
1. **`TODAY` (No-Scale Fat-Loss Command Center)**
   - **Execution Hero:** `CUT STREAK` (consecutive days hitting ≥75% daily execution), segmented 16-block progress bar, interactive 14-day deficit consistency matrix, and `+ CHECK-IN` sheet (weekly clothing/waist fit check + optional scale entry when near one).
   - **3 Daily Non-Negotiables:**
     1. Protein at every meal *(Dal, Paneer, Dahi, Soya, Sprouts)*
     2. Portioned snacks only *(Fruit + 1 cupped bowl chana/makhana)*
     3. 2.5L water finished
   - **Standalone Movement Module:** 5m / 10m / 15m bedroom bodyweight bursts or brisk walk—callable anytime without needing to study first.
2. **`FOCUS` (IB Study + Break Bank)**
   - Subject-tagged countdown timer (`25m / 45m / 60m`) for *Math AA, Bio HL, TOK, HL Essay, Past Papers*.
   - Optional `Require Movement for Break` gate.
   - Break Bank wallet to keep scrolling/phone breaks intentional and bounded.
3. **`COACH` (Gemini AI Fat-Loss Advisor)**
   - Context-aware Gemini chat + 1-tap quick prompts tailored to no-scale fat loss, Indian vegetarian home meals, bedroom fat-burn, and IB stress.

---

## 4. Folder Structure
- `preview/` — Interactive 1:1 iPhone 14 UI & animation preview (React + Vite) for rapid visual iteration on Windows.
- `ios/` *(Next Phase)* — Native SwiftUI codebase (`project.yml` for XcodeGen + GitHub Actions `macos-latest` `.ipa` build for Windows sideloading via Sideloadly / SideStore).
