# SkillSwap — Student Skill Exchange

> **Skill Lab Project Submission (AIML 2026)** & **Apple Swift Student Challenge App Playground**

---

## 1. Project Title & Problem Statement

**Project Title:** SkillSwap — Student Skill Exchange (`Learn ↔ Teach ↔ Exchange Skills`)

**Problem Statement:**
Students want to learn practical skills—such as SwiftUI, UI/UX design, guitar, calculus, video editing, or conversational languages—but often cannot afford expensive paid courses or private tutoring. **SkillSwap** solves this by connecting students within a zero-cost peer-to-peer skill exchange economy powered by **1-for-1 Mutual Swaps**, **Time-Credit Escrow**, and free **Campus Skill Jams**.

---

## 2. Key Features

- **Student Login, Sign-Up & Demo Access (`LoginView` / `ContentView`):** Email/password authentication with show/hide password toggle, new student onboarding, and one-tap **Demo Student** access.
- **Interactive Onboarding Skill Picker (`OnboardingView`):** Students choose skills they can teach and want to learn to personalize Discover matches immediately.
- **2×2 Home Hub (`HomeView`):** Quick navigation tiles for **Learn** (Discover List), **Teach** (Add Skill with live NLP tags), **Swap** (Skill Constellation Graph), and **Session** (Active Swaps & Studio).
- **Smart Matching & Skill Constellation Graph (`DiscoverView` + `SkillConstellationView`):** `SkillMatchEngine` ranks peers from `40%–99%` by mutual skill overlap, category affinity, and shared availability; toggle between **List** and an interactive orbital `SwiftUI Canvas` graph.
- **Time-Credit Escrow & Campus Safety (`ProposeSwapSheet` + `SwapWorkspaceView`):** Every student starts with `3` Swap Credits. Credit-based bookings lock `1` credit safely in **Escrow** until mutual completion (or instant refund on cancellation), alongside verification shields and an active **Campus Meetup Safety Check-In**.
- **3-in-1 Live Swap Studio (`SwapStudioView`):**
  1. **Fair Split-Timer:** Two-half `20:00` countdown ring with `.sensoryFeedback` role-switch cues.
  2. **Sketch Whiteboard (`SwiftUI Canvas`):** Draw UI wireframes, math graphs, or chord charts and save snapshots directly into session chat.
  3. **Voice-Guided Recall Flashcards (`NaturalLanguage` + `AVFoundation`):** Extracts concepts offline and speaks cards aloud in English, Spanish, French, or Japanese (`AVSpeechSynthesizer`).
- **Verified Skill Proof Micro-Credentials (`SkillProofView`):** Completing a swap unlocks behavioral endorsement tags (*Patient Mentor*, *Visual Explainer*, *Hands-On Practice*) and a shareable credential card (`ShareLink`).
- **Campus Circles (`BoardView`):** Join or host free group **Skill Jams** or answer **Help Board** requests for `+1` Swap Credit.
- **Impact Analytics & Pay-It-Forward Ripple (`ImpactDashboardView`):** `Swift Charts` (`BarMark`) breakdown of hours exchanged by discipline, estimated tuition saved (`$45/hr`), milestone badges, and a vertical **Pay-It-Forward Ripple Chain**.
- **Offline Persistence & Unit Tests:** `UserDefaults` JSON persistence across app launches and 5 `XCTest` unit tests in `SkillSwapTests`.

---

## 3. Tools & Technologies Used

- **IDE & Compiler:** Xcode **27.3** (`Build 27C47`), Swift **6.4** (`SWIFT_VERSION = 6.0`)
- **Operating Systems / Targets:** iOS / iPadOS `17.0+`, macOS `14.0+` (Apple Silicon `arm64` & Intel `x86_64`), Mac Catalyst, and Swift Playgrounds (`.swiftpm`)
- **Apple Frameworks Used:**
  - `SwiftUI` & `SwiftUI Canvas` (UI, orbital skill graph, interactive drawing pad)
  - `Observation` (`@Observable` reactive store)
  - `TipKit` (contextual feature discovery popovers)
  - `NaturalLanguage` (`NLTagger` on-device keyword extraction)
  - `AVFoundation` (`AVSpeechSynthesizer` offline read-aloud coaching in English, Spanish, French, and Japanese — `en-US`, `es-ES`, `fr-FR`, `ja-JP`)
  - `Swift Charts` (`BarMark` analytics dashboard)
  - `XCTest` (automated unit tests)
- **Project Formats Included:** Both `SkillSwap.xcodeproj` (standard Xcode project) and `Package.swift` (`.swiftpm` App Playground).

---

## 4. ML / NLP Model, Dataset & Accuracy (If Used)

- **Model Used:** No custom `.mlmodel` or `.mlpackage` file is used. Instead, SkillSwap uses Apple's built-in on-device **`NaturalLanguage` framework (`NLTagger`)** with `.lexicalClass` tagging to extract nouns, verbs, and adjectives from user-entered skill titles and session descriptions.
- **Dataset:** Self-contained, offline sample dataset (`SampleData.swift`) featuring 6 student peer profiles across majors, starter swap sessions, community help posts, and campus Skill Jams—no external dataset or server API required.
- **Evaluation:** Verified via deterministic unit tests (`SkillSwapTests`) covering keyword extraction, category token matching (`LessonPlanner.suggestCategory`), and `SkillMatchEngine` scoring (`40%–99%`), passing `5/5` tests with `0` failures.

---

## 5. Steps to Run the Project

1. Clone the repository:
   ```zsh
   git clone https://github.com/Mithun-gowda-M/SkillSwap.git
   cd SkillSwap
   ```
2. Open **`SkillSwap.xcodeproj`** in **Xcode 27.3** (or double-click the `SkillSwap.swiftpm` folder to open in Swift Playgrounds):
   ```zsh
   open SkillSwap.xcodeproj
   ```
3. Select the **`SkillSwap`** scheme and choose either an **iOS Simulator** (iPhone/iPad) or **My Mac**.
4. Press **`Cmd + R`** to run the app (or **`Cmd + U`** to run the `SkillSwapTests` suite).
5. On the Login screen, sign in/up or tap **"Continue as Demo Student (Alex Rivera)"** to explore all features immediately.

---

## 6. Prototype Screenshots, Figma Link & Sketches

- **Figma Prototype Link (Public — Anyone with the link can view):** [SkillSwap — Student Skill Exchange (AIML 2026)](https://www.figma.com/make/5HETvBlCvcrxHBJIGxAjzW/SkillSwap-%E2%80%94-Student-Skill-Exchange--AIML-2026-) (`https://www.figma.com/make/5HETvBlCvcrxHBJIGxAjzW/SkillSwap-%E2%80%94-Student-Skill-Exchange--AIML-2026-`)
- **Submission Report PDF:** [`SkillSwap_SkillLab_Submission_MithunGowdaM_1BY26AI421.pdf`](./SkillSwap_SkillLab_Submission_MithunGowdaM_1BY26AI421.pdf) — Complete 15-page AIML 2026 submission report with all 8 cropped notebook scans, walkthroughs, Figma link, 12 screenshots, and repository documentation.
- **Working Sketches:** See the 8 original hand-drawn notebook photos in [`initial skecth/notebook_photos/`](./initial%20skecth/notebook_photos), the cropped & scan-cleaned versions in [`initial skecth/cropped_sketches/`](./initial%20skecth/cropped_sketches), the 6-page sketch PDF [`initial skecth/SkillSwap_Sketchbook_6Pages.pdf`](./initial%20skecth/SkillSwap_Sketchbook_6Pages.pdf), and [`initial skecth/SKETCHBOOK_GUIDE.md`](./initial%20skecth/SKETCHBOOK_GUIDE.md).

| Screen | Screenshot | Caption |
| :--- | :---: | :--- |
| **Login** | ![Login](./screenshots/01_login.png) | Student Login & Sign-Up screen with password visibility toggle and one-tap Demo access. |
| **Onboarding** | ![Onboarding](./screenshots/02_onboarding.png) | Interactive skill picker where students select skills they teach and want to learn. |
| **Home Hub** | ![Home](./screenshots/03_home.png) | 2×2 Quick Action Hub (`Learn`, `Teach`, `Swap`, `Session`) with live savings and active session shortcuts. |
| **Discover (List)** | ![Discover List](./screenshots/04_discover_list.png) | Ranked peer matches with Mutual Swap spotlights, category filters, and Match % rings. |
| **Skill Constellation** | ![Skill Graph](./screenshots/05_skill_graph.png) | Interactive `SwiftUI Canvas` orbital graph highlighting 1-for-1 mutual swaps in green. |
| **Student Detail** | ![Student Detail](./screenshots/06_student_detail.png) | Peer profile displaying verification shield, taught topics, and mutual swap overlap. |
| **Swap Workspace** | ![Swap Workspace](./screenshots/07_swap_workspace.png) | Active swap hub with Campus Safety Check-In, milestones, chat, and Swap Studio launcher. |
| **Live Swap Studio** | ![Swap Studio](./screenshots/08_swap_studio.png) | 3-in-1 studio with 20:00 Split Timer, Canvas Whiteboard, and Voice-Guided NLP Flashcards. |
| **Verified Skill Proof** | ![Skill Proof](./screenshots/09_skill_proof.png) | Shareable peer micro-credential card unlocked upon completing a swap with behavioral tags. |
| **Campus Circles** | ![Campus Circles](./screenshots/10_campus_circles.png) | Free small-group Skill Jams and peer Help Board for earning extra Swap Credits. |
| **Impact & Ripple** | ![Impact Charts](./screenshots/11_impact_charts.png) | `Swift Charts` discipline breakdown, milestone badges, and Pay-It-Forward Ripple Chain. |
| **Profile & Ledger** | ![Profile](./screenshots/12_profile.png) | Editable student profile, skills manager, and transparent Swap Credit & Escrow ledger. |

---

## 7. Student Details

- **Name:** Mithun Gowda M
- **Roll Number:** 1BY26AI421
- **Section:** 2nd Year AIML - C
- **GitHub:** https://github.com/Mithun-gowda-M/SkillSwap
