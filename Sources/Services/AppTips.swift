import TipKit

struct SkillGraphTip: Tip {
    var title: Text {
        Text("Interactive Skill Constellation")
    }

    var message: Text? {
        Text("Switch to Skill Graph to explore your campus network visually—green orbits highlight 1-for-1 Mutual Swaps.")
    }

    var image: Image? {
        Image(systemName: "circle.hexagongrid.fill")
    }
}

struct SwapStudioTip: Tip {
    var title: Text {
        Text("Launch Live Swap Studio")
    }

    var message: Text? {
        Text("Run a fair 20/20 split timer, sketch wireframes or chords on the live canvas, and test understanding with voice flashcards.")
    }

    var image: Image? {
        Image(systemName: "wand.and.stars")
    }
}

struct EscrowTrustTip: Tip {
    var title: Text {
        Text("Protected by Time-Credit Escrow")
    }

    var message: Text? {
        Text("Your credit stays safely in escrow until both students complete the session—cancel anytime for an instant refund.")
    }

    var image: Image? {
        Image(systemName: "lock.shield.fill")
    }
}
