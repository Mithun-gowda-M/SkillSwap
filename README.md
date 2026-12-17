# SkillSwap — Student Skill Exchange

An offline-first SwiftUI App Playground (`.swiftpm`) built for the **Apple Swift Student Challenge**.

## Problem Statement
Students want to learn new skills but often cannot afford paid courses or tutoring. **SkillSwap** transforms a campus into a zero-cost peer learning network where students trade skills through **1-for-1 Mutual Swaps**, **Time-Credit Escrow**, and **Campus Skill Jams**.

## Innovations & Apple Frameworks
- **Student Login, Sign-Up & Home Hub (`ContentView` / `LoginView` / `HomeView`)**: Clean student Login/Sign-Up screen (plus one-tap demo access for Swift Student Challenge judges) leading into a 2×2 **Home** dashboard (`Learn`, `Teach`, `Swap`, `Session`).
- **Interactive Skill Constellation Graph (`SwiftUI Canvas`)**: Visualize yourself at the center of an orbital peer network where inner-orbit green curves highlight 1-for-1 Mutual Swaps and outer dashed arcs represent Credit Swaps.
- **Live Swap Studio (`SwapStudioView`)**:
  - **Fair Split-Timer**: Two-half session timer with circular progress ring and `.sensoryFeedback` cues so both students get equal teaching and learning time.
  - **Interactive Sketch Whiteboard (`SwiftUI Canvas`)**: Draw UI wireframes, math graphs, or chord diagrams together and save snapshots straight into session chat.
  - **Voice-Guided Recall Flashcards (`NaturalLanguage` + `AVFoundation`)**: Extracts key concepts via `NLTagger` and reads cards aloud in English, Spanish, or Japanese with `AVSpeechSynthesizer` for language learners and auditory accessibility.
- **Time-Credit Escrow, Campus Safety & Verification Tiers**: Credits stay protected in escrow until mutual completion, peers show verification tiers, and active meetups include a **Campus Safety Check-In**.
- **Verified Skill Proof Micro-Credentials (`SkillProofView`)**: Completed swaps generate shareable peer credential cards featuring milestones, mastered cards, and qualitative behavioral endorsement tags (*Patient Mentor*, *Visual Explainer*, *Hands-On Practice*).
- **Contextual Discovery (`TipKit`)**: Built-in `TipKit` popovers help first-time judges and students discover the Skill Graph, Escrow, and Live Swap Studio effortlessly.
- **Campus Skill Jams & Impact Analytics (`Swift Charts`)**: Join or host free micro-workshops (`Skill Jams`), visualize hours exchanged by discipline with `Charts`, unlock milestone badges, and track the **Pay-It-Forward Ripple Chain**.
- **Offline Persistence & Automated Tests (`UserDefaults` + `XCTest`)**: Saves skills, credits, escrow state, swaps, and profile edits locally across launches, backed by `SkillSwapTests` covering matching, escrow, NLP planning, and persistence.

## Compatibility & Opening the Project
- **macOS (Apple Silicon & Intel, macOS 14.0+):** Open `SkillSwap.swiftpm` in **Xcode** and select **SkillSwapMac** (`My Mac`) or **SkillSwap** (`My Mac (Mac Catalyst)` / `My Mac (Designed for iPad)`).
- **Swift Playgrounds (Mac & iPad) / Swift Student Challenge:** Double-click `SkillSwap.swiftpm` to open directly as an iOS/iPadOS App Playground (`iOS 17.0+`).
