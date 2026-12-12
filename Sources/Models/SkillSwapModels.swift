import SwiftUI

enum SkillCategory: String, CaseIterable, Identifiable, Codable, Hashable {
    case coding = "Coding"
    case design = "Design"
    case music = "Music"
    case languages = "Languages"
    case academics = "Academics"
    case media = "Media"
    case career = "Speaking"

    var id: String { rawValue }

    var symbolName: String {
        switch self {
        case .coding: return "chevron.left.forwardslash.chevron.right"
        case .design: return "paintpalette.fill"
        case .music: return "guitars.fill"
        case .languages: return "bubble.left.and.bubble.right.fill"
        case .academics: return "function"
        case .media: return "camera.fill"
        case .career: return "mic.fill"
        }
    }

    var accentColor: Color {
        switch self {
        case .coding: return .indigo
        case .design: return .pink
        case .music: return .orange
        case .languages: return .teal
        case .academics: return .blue
        case .media: return .purple
        case .career: return .mint
        }
    }
}

enum SkillProficiency: String, CaseIterable, Identifiable, Codable, Hashable {
    case peerMentor = "Peer Mentor"
    case intermediate = "Intermediate"
    case advanced = "Advanced"

    var id: String { rawValue }
}

enum SessionFormat: String, CaseIterable, Identifiable, Codable, Hashable {
    case campusLibrary = "Campus Library"
    case videoCall = "Video Call"
    case studentCafe = "Student Café"
    case studyLounge = "Study Lounge"

    var id: String { rawValue }

    var symbolName: String {
        switch self {
        case .campusLibrary: return "books.vertical.fill"
        case .videoCall: return "video.fill"
        case .studentCafe: return "cup.and.saucer.fill"
        case .studyLounge: return "sofa.fill"
        }
    }
}

struct FlashcardItem: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var prompt: String
    var answer: String
    var isMastered: Bool = false
}

struct SkillOffering: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String
    var category: SkillCategory
    var proficiency: SkillProficiency
    var sessionOverview: String
    var sampleTopics: [String]
    var flashcards: [FlashcardItem] = []
}

struct LearningGoal: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var skillName: String
    var category: SkillCategory
    var whyLearning: String
}

enum VerificationTier: String, Codable, Hashable {
    case campusVerified = "Campus ID Verified"
    case peerEndorsed = "Peer Endorsed"
    case topMentor = "Distinguished Mentor"

    var symbolName: String {
        switch self {
        case .campusVerified: return "checkmark.shield.fill"
        case .peerEndorsed: return "person.badge.shield.checkmark.fill"
        case .topMentor: return "rosette"
        }
    }

    var badgeColor: Color {
        switch self {
        case .campusVerified: return .blue
        case .peerEndorsed: return .teal
        case .topMentor: return .indigo
        }
    }
}

enum BehaviorTagPresets {
    static let all: [String] = [
        "Patient Mentor",
        "Visual Explainer",
        "Hands-On Practice",
        "On-Time",
        "Confidence Builder"
    ]
}

struct StudentProfile: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String
    var major: String
    var year: String
    var university: String
    var avatarColorName: String
    var bio: String
    var teachingSkills: [SkillOffering]
    var learningGoals: [LearningGoal]
    var availability: [String]
    var preferredFormats: [SessionFormat]
    var rating: Double
    var completedSwapsCount: Int
    var verificationTier: VerificationTier = .campusVerified
    var endorsements: [String]

    var initials: String {
        let parts = name.split(separator: " ")
        let letters = parts.prefix(2).compactMap { $0.first }
        return String(letters)
    }

    var avatarColor: Color {
        ColorPalette.color(named: avatarColorName)
    }
}

struct SwapMatch: Identifiable, Hashable {
    var id: UUID { student.id }
    let student: StudentProfile
    let theyTeachYouWant: [SkillOffering]
    let youTeachTheyWant: [SkillOffering]
    let isMutualSwap: Bool
    let matchScore: Int
    let matchHeadline: String
}

enum SwapStatus: String, CaseIterable, Codable {
    case pendingIncoming = "Incoming"
    case pendingOutgoing = "Sent"
    case active = "Active"
    case completed = "Completed"
    case declined = "Declined"
}

enum SwapType: String, Codable {
    case mutual = "1-for-1 Swap"
    case creditBased = "1 Swap Credit"
}

struct SwapMilestone: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var title: String
    var isDone: Bool
}

struct SwapMessage: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var senderIsMe: Bool
    var senderName: String
    var text: String
    var timestampLabel: String
}

struct SkillSwapSession: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var peerId: UUID
    var peerName: String
    var peerMajor: String
    var peerAvatarColorName: String
    var skillToLearn: String
    var skillToLearnCategory: SkillCategory
    var skillToTeach: String?
    var swapType: SwapType
    var status: SwapStatus
    var scheduledSlot: String
    var format: SessionFormat
    var introNote: String
    var milestones: [SwapMilestone]
    var messages: [SwapMessage]
    var flashcards: [FlashcardItem] = []
    var sketchCount: Int = 0
    var isEscrowLocked: Bool = false
    var isCampusCheckedIn: Bool = false
    var behavioralTags: [String] = []
    var endorsementLeft: String?

    var peerInitials: String {
        let parts = peerName.split(separator: " ")
        return String(parts.prefix(2).compactMap { $0.first })
    }

    var peerAvatarColor: Color {
        ColorPalette.color(named: peerAvatarColorName)
    }
}

struct HelpRequestPost: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var authorName: String
    var authorMajor: String
    var authorColorName: String
    var neededSkill: String
    var category: SkillCategory
    var offeredSkill: String
    var urgencyLabel: String
    var details: String
    var isRespondedByMe: Bool
    var isPostedByMe: Bool

    var authorInitials: String {
        let parts = authorName.split(separator: " ")
        return String(parts.prefix(2).compactMap { $0.first })
    }

    var authorColor: Color {
        ColorPalette.color(named: authorColorName)
    }
}

struct SkillJamCircle: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var title: String
    var hostName: String
    var hostMajor: String
    var hostColorName: String
    var category: SkillCategory
    var format: SessionFormat
    var timeLabel: String
    var maxSeats: Int
    var takenSeats: Int
    var isJoined: Bool
    var summary: String
    var agenda: [String]

    var hostInitials: String {
        let parts = hostName.split(separator: " ")
        return String(parts.prefix(2).compactMap { $0.first })
    }

    var hostColor: Color {
        ColorPalette.color(named: hostColorName)
    }

    var seatsRemaining: Int {
        max(0, maxSeats - takenSeats)
    }
}

struct RippleLink: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var fromName: String
    var toName: String
    var skillName: String
    var category: SkillCategory
    var stepLabel: String
}

struct CategoryImpactStat: Identifiable {
    var id: SkillCategory { category }
    let category: SkillCategory
    let hours: Int
    let estimatedSavings: Int
}

struct AchievementBadge: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let symbolName: String
    let color: Color
    let progress: Int
    let target: Int

    var isUnlocked: Bool {
        progress >= target
    }
}

struct CreditTransaction: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var title: String
    var subtitle: String
    var delta: Int
    var dateLabel: String
}

enum ColorPalette {
    static func color(named name: String) -> Color {
        switch name {
        case "indigo": return .indigo
        case "pink": return .pink
        case "teal": return .teal
        case "orange": return .orange
        case "purple": return .purple
        case "blue": return .blue
        case "mint": return .mint
        case "green": return .green
        default: return .indigo
        }
    }
}
