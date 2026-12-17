import XCTest
@testable import AppModule

@MainActor
final class SkillSwapTests: XCTestCase {
    func testMutualMatchDetectionAndRanking() {
        let store = SkillSwapStore(persistenceKey: nil)
        let matches = store.rankedMatches()

        XCTAssertFalse(matches.isEmpty)
        let topMatch = matches[0]
        XCTAssertTrue(topMatch.isMutualSwap)
        XCTAssertGreaterThanOrEqual(topMatch.matchScore, 80)
        XCTAssertLessThanOrEqual(topMatch.matchScore, 99)
    }

    func testEscrowLockAndRefundLifecycle() {
        let store = SkillSwapStore(persistenceKey: nil)
        let startingCredits = store.swapCredits
        let peer = store.peers[2] // Priya Nair
        let skill = peer.teachingSkills[0]

        store.proposeSwap(
            to: peer,
            skillToLearn: skill,
            skillToTeach: nil,
            slot: "Tue 2–4 PM",
            format: .campusLibrary,
            note: "Would love help with Calculus!"
        )

        XCTAssertEqual(store.swapCredits, startingCredits - 1)
        XCTAssertEqual(store.escrowedCredits, 1)

        guard let created = store.swaps.first else {
            XCTFail("Expected swap to be created")
            return
        }
        XCTAssertTrue(created.isEscrowLocked)

        store.declineSwap(created)
        XCTAssertEqual(store.swapCredits, startingCredits)
        XCTAssertEqual(store.escrowedCredits, 0)
    }

    func testMutualSwapCompletionAwardsCreditAndAppendsRipple() {
        let store = SkillSwapStore(persistenceKey: nil)
        let startingCredits = store.swapCredits
        let startingRippleCount = store.rippleChain.count
        guard let activeSwap = store.activeSwaps.first else {
            XCTFail("Expected starter active swap")
            return
        }

        store.completeSwap(
            activeSwap,
            endorsement: "Super clear Auto Layout tips!",
            behavioralTags: ["Patient Mentor", "Visual Explainer"]
        )

        XCTAssertEqual(store.swapCredits, startingCredits + 1)
        XCTAssertEqual(store.rippleChain.count, startingRippleCount + 1)
        XCTAssertEqual(store.completedSwaps.first?.behavioralTags.count, 2)
    }

    func testLessonPlannerExtractsKeywordsAndBuildsFlashcards() {
        let keywords = LessonPlanner.extractFocusKeywords(from: "SwiftUI Animations and Interactive Canvas")
        XCTAssertFalse(keywords.isEmpty)

        let category = LessonPlanner.suggestCategory(for: "Acoustic Guitar Chords")
        XCTAssertEqual(category, .music)

        let cards = LessonPlanner.buildFlashcards(
            skillName: "Spanish Conversation",
            overview: "Everyday speaking practice",
            category: .languages
        )
        XCTAssertEqual(cards.count, 3)
    }

    func testPersistenceRoundTripAndReset() {
        let testKey = "skillswap_unit_test_\(UUID().uuidString)"
        defer { UserDefaults.standard.removeObject(forKey: testKey) }

        let store = SkillSwapStore(persistenceKey: testKey)
        store.login(email: "test.student@uni.edu", password: "secret")
        store.updateProfile(
            name: "Test Student",
            major: "Design",
            year: "Junior",
            university: "Tech University",
            bio: "Testing persistence"
        )
        store.addTeachingSkill(name: "Watercolor", category: .design, proficiency: .intermediate, overview: "Color blending")

        let reloaded = SkillSwapStore(persistenceKey: testKey)
        XCTAssertTrue(reloaded.isAuthenticated)
        XCTAssertEqual(reloaded.myProfile.name, "Test Student")
        XCTAssertTrue(reloaded.myProfile.teachingSkills.contains { $0.name == "Watercolor" })

        reloaded.resetDemoData()
        XCTAssertFalse(reloaded.isAuthenticated)
        XCTAssertEqual(reloaded.swapCredits, 3)
    }
}
