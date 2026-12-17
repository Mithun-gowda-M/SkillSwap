# SkillSwap — Full Sketchbook, Working Logic & Interface Connections

This folder contains the complete **6-page hand-drawn sketchbook pack** (6 individual pages + combined 6-page PDF [`SkillSwap_Sketchbook_6Pages.pdf`](./SkillSwap_Sketchbook_6Pages.pdf)) illustrating how **SkillSwap** works, how every screen connects, and which Apple frameworks power each feature.

---

## Files in `initial skecth/`

- [`SkillSwap_Sketchbook_6Pages.pdf`](./SkillSwap_Sketchbook_6Pages.pdf) — Complete 6-page printable/drawable sketchbook PDF
- [`page_1_architecture_flow.jpg`](./page_1_architecture_flow.jpg) — **Page 1:** Concept, Apple Frameworks Stack & Master Flowchart
- [`page_2_auth_onboarding_home.jpg`](./page_2_auth_onboarding_home.jpg) — **Page 2:** Login (`ContentView`), Onboarding Skill Picker & 2×2 Home Hub
- [`page_3_discover_graph_escrow.jpg`](./page_3_discover_graph_escrow.jpg) — **Page 3:** Discover List, Interactive Skill Constellation Graph, Verification & Escrow Proposal
- [`page_4_swaps_live_studio.jpg`](./page_4_swaps_live_studio.jpg) — **Page 4:** Active Swaps, Safety Check-In & 3-in-1 Live Swap Studio
- [`page_5_proof_campus_circles.jpg`](./page_5_proof_campus_circles.jpg) — **Page 5:** Behavioral Endorsements, Verified Skill Proof & Campus Circles
- [`page_6_profile_nlp_charts.jpg`](./page_6_profile_nlp_charts.jpg) — **Page 6:** Profile, On-Device NLP Skill Tags, Credit Ledger & Swift Charts Ripple Dashboard

---

## Apple Frameworks & Tools Used

| Apple Framework / Tool | Where It Is Used | What It Powers |
| :--- | :--- | :--- |
| **SwiftUI** | All views (`Sources/Views/*`) | Declarative UI, NavigationStack, 5-tab `MainTabView`, sheets, and animations |
| **SwiftUI `Canvas`** | `SkillConstellationView`, `SwapStudioView` | Orbital peer match graph & live finger/Pencil drawing whiteboard |
| **Observation (`@Observable`)** | `SkillSwapStore`, `SpeechCoach` | Reactive single-source-of-truth state across all 5 tabs |
| **`TipKit`** | `AppTips.swift`, `DiscoverView`, `ProposeSwapSheet`, `SwapWorkspaceView` | Contextual popovers guiding judges & students through Skill Graph, Escrow, and Swap Studio |
| **`NaturalLanguage` (`NLTagger`)** | `LessonPlanner.swift`, `AddTeachingSkillSheet` | On-device concept extraction for skill tags, milestones, and recall flashcards |
| **`AVFoundation` (`AVSpeechSynthesizer`)** | `SpeechCoach.swift`, `SwapStudioView` | Offline read-aloud & pronunciation coaching in English, Spanish, and Japanese |
| **Swift `Charts` (`BarMark`)** | `ImpactDashboardView.swift` | Visualizes hours exchanged across skill disciplines |
| **Sensory Feedback** | `SwapStudioView.swift` | Tactile `.sensoryFeedback(.success, ...)` cues when switching split-timer halves |
| **App Playground (`.swiftpm`)** | `Package.swift` | Offline-first Apple Swift Student Challenge project format for Xcode & Swift Playgrounds |

---

## Page-by-Page Working & Interface Connections

### Page 1 — Architecture, Tech Stack & Master Flow
- **Core Idea:** Students trade skills **1-for-1** (0 credits spent) or book any session using **1 Swap Credit** protected by **Time-Credit Escrow** (every student starts with 3 credits and earns +1 by teaching, answering the Help Board, or hosting a Skill Jam).
- **Master Navigation Flow:**
  `LoginView (ContentView)` → *(New Sign Up)* → `OnboardingView` → `MainTabView (5 Tabs: Home | Discover | Swaps | Circles | Profile)`

### Page 2 — Auth, Onboarding & 2×2 Home Hub
- `LoginView` (`Sources/Views/Auth/LoginView.swift`): Supports Email/Password **Login**, **Sign Up** (name, major, email, password), and a one-tap **Continue as Demo Student** button.
  - Existing user / Demo → goes straight to `HomeView`.
  - New Sign Up → goes to `OnboardingView` (3-page intro + interactive `I Can Teach` / `I Want to Learn` chip picker) → `HomeView`.
- `HomeView` (`Sources/Views/Home/HomeView.swift`): Displays savings summary + **2×2 Quick Action Grid**:
  - **Learn** → switches to `Discover` tab (List mode)
  - **Teach** → opens `AddTeachingSkillSheet` (live `NLTagger` concepts)
  - **Swap** → switches to `Discover` tab (**Skill Graph** mode)
  - **Session** → switches to `Swaps` tab

### Page 3 — Discovery, Skill Constellation Graph & Time-Credit Escrow
- `DiscoverView` + `SkillConstellationView`: `SkillMatchEngine` computes a `40–99%` match score from token overlap, categories, availability, and meetup formats.
  - Toggle `[List | Skill Graph]` (with `TipKit` `SkillGraphTip`): inner green orbit = Mutual 1-for-1 Swaps; outer dashed orbit = Credit Swaps.
- Tap any peer → `StudentDetailView`: Shows `VerificationTier` badge, session topics, `"You teach this!"` highlights, and **Propose Skill Swap** button.
- `ProposeSwapSheet`: Choose **1-for-1 Mutual Swap (Free)** or **Use 1 Swap Credit** (with `EscrowTrustTip` — credit moves into `escrowedCredits`). Sending adds the session to `SwapsView`.

### Page 4 — Active Swaps, Safety Check-In & Live Swap Studio
- `SwapsView`: Segmented into **Active**, **Requests** (`Accept` / `Decline` / `Simulate Peer Accept`), and **Completed**.
- `SwapWorkspaceView`: Shows `YOU LEARN ↔ YOU GIVE`, Escrow protection notice, **Campus Meetup Safety Check-In** toggle, milestone checklist, peer chat, and **Launch Live Swap Studio** (`SwapStudioTip`).
- `SwapStudioView` (Full-Screen 3-in-1 Studio):
  1. **Split Timer:** Fair 20:00 Phase 1 / Phase 2 countdown ring with `.sensoryFeedback` role-switch button.
  2. **Whiteboard:** `SwiftUI Canvas` drawing pad + color palette + **Save Sketch Snapshot to Notes** (logs directly to session chat).
  3. **Flashcards:** Interactive flip-cards generated by `LessonPlanner` (`NLTagger`) with **Listen** button (`AVSpeechSynthesizer` in `en-US`, `es-ES`, `ja-JP`).

### Page 5 — Completion, Verified Skill Proof & Campus Circles
- Tapping **Mark Session Complete** opens the wrap-up sheet where students select **Behavioral Endorsement Tags** (*Patient Mentor*, *Visual Explainer*, *Hands-On Practice*, *On-Time*, *Confidence Builder*) + note.
  - Releases escrowed credit, awards `+1` Swap Credit (for mutual swaps), and appends a hop to the **Pay-It-Forward Ripple Chain**.
- Completed swaps unlock **View Verified Skill Proof** (`SkillProofView`), a shareable micro-credential card (`ShareLink`).
- `BoardView` (`Circles` tab): Switch between **Skill Jams** (free group micro-workshops with seat counter & agenda) and **Help Board** (answer quick student requests for `+1` credit).

### Page 6 — Profile, NLP Skill Tagging & Swift Charts Impact
- `ProfileView`: Shows Credits, Escrowed Credits, Hours Exchanged, Estimated Course Savings (`$45/hr`), editable **Skills I Can Teach** & **Skills I Want to Learn**, **Swap Credit Ledger**, **Replay Skill Picker**, **Back to Login Screen**, and **Reset Demo Data**.
- `AddTeachingSkillSheet`: Uses `NaturalLanguage` (`NLTagger`) in real time to auto-suggest category and display lesson concept pills as you type.
- `ImpactDashboardView`: Displays total savings hero banner, **Swift Charts** `BarMark` chart (`Hours Exchanged by Discipline`), vertical **Pay-It-Forward Ripple Chain**, and 2×2 **Achievement Badges** grid.
