import Foundation
import NaturalLanguage

/// Uses Apple's on-device NaturalLanguage framework to extract key concepts
/// from a skill title/overview and generate structured Swap Studio agendas & flashcards.
enum LessonPlanner {
    static func extractFocusKeywords(from text: String) -> [String] {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }

        let tagger = NLTagger(tagSchemes: [.lexicalClass])
        tagger.string = trimmed

        var keywords: [String] = []
        let options: NLTagger.Options = [.omitWhitespace, .omitPunctuation, .omitOther]

        tagger.enumerateTags(in: trimmed.startIndex..<trimmed.endIndex, unit: .word, scheme: .lexicalClass, options: options) { tag, range in
            guard let tag else { return true }
            if tag == .noun || tag == .verb || tag == .adjective {
                let word = String(trimmed[range])
                if word.count > 2 && !keywords.contains(where: { $0.caseInsensitiveCompare(word) == .orderedSame }) {
                    keywords.append(word.capitalized)
                }
            }
            return keywords.count < 5
        }
        return keywords
    }

    static func suggestCategory(for skillText: String) -> SkillCategory {
        let lower = skillText.lowercased()
        let tokens = Set(lower.components(separatedBy: CharacterSet.alphanumerics.inverted).filter { !$0.isEmpty })

        if lower.contains("swift") || lower.contains("python") || lower.contains("code") || lower.contains("react") || tokens.contains("sql") || tokens.contains("app") || tokens.contains("java") {
            return .coding
        } else if lower.contains("figma") || lower.contains("design") || lower.contains("sketch") || tokens.contains("ui") || tokens.contains("ux") {
            return .design
        } else if lower.contains("guitar") || lower.contains("piano") || lower.contains("music") || lower.contains("audio") || lower.contains("sing") || lower.contains("chord") {
            return .music
        } else if lower.contains("spanish") || lower.contains("japanese") || lower.contains("french") || lower.contains("language") {
            return .languages
        } else if lower.contains("calc") || lower.contains("math") || lower.contains("algebra") || lower.contains("physics") || tokens.contains("bio") || lower.contains("biology") {
            return .academics
        } else if lower.contains("video") || lower.contains("photo") || lower.contains("film") || lower.contains("edit") {
            return .media
        } else if lower.contains("speak") || lower.contains("pitch") || lower.contains("essay") || lower.contains("resume") {
            return .career
        }
        return .coding
    }

    static func buildFlashcards(skillName: String, overview: String, category: SkillCategory) -> [FlashcardItem] {
        let keywords = extractFocusKeywords(from: "\(skillName) \(overview)")
        let primaryTopic = keywords.first ?? skillName

        switch category {
        case .coding:
            return [
                FlashcardItem(
                    prompt: "What is the core building block of \(skillName)?",
                    answer: "Break problems into small, testable units around \(primaryTopic) before scaling up."
                ),
                FlashcardItem(
                    prompt: "How do you debug faster during a peer session?",
                    answer: "Read the exact error line first, isolate minimal inputs, and verify state changes step by step."
                ),
                FlashcardItem(
                    prompt: "What's your 15-minute post-swap practice goal?",
                    answer: "Rebuild one small working example from memory without copying starter code."
                )
            ]
        case .design:
            return [
                FlashcardItem(
                    prompt: "What improves clarity fastest in \(skillName)?",
                    answer: "Consistent spacing rhythm, clear visual hierarchy, and limiting competing accent colors."
                ),
                FlashcardItem(
                    prompt: "Why use reusable components & Auto Layout?",
                    answer: "Changes propagate across every screen automatically and adapt cleanly across device sizes."
                ),
                FlashcardItem(
                    prompt: "How should you critique a peer's prototype?",
                    answer: "Test whether a first-time user spots the primary action within 3 seconds."
                )
            ]
        case .music:
            return [
                FlashcardItem(
                    prompt: "What matters more than speed when starting \(skillName)?",
                    answer: "Steady rhythm and relaxed hand posture—speed naturally follows clean muscle memory."
                ),
                FlashcardItem(
                    prompt: "How to fix buzz or muted notes quickly?",
                    answer: "Place fingers right behind the fret wire and curve knuckles so adjacent strings ring freely."
                ),
                FlashcardItem(
                    prompt: "Best 10-minute daily habit?",
                    answer: "Practice slow chord transitions with a metronome at 65 BPM."
                )
            ]
        case .languages:
            return [
                FlashcardItem(
                    prompt: "How do you build speaking confidence in \(skillName)?",
                    answer: "Speak in full short thoughts without pausing to self-correct every grammar detail."
                ),
                FlashcardItem(
                    prompt: "What 3 phrases unlock most conversations?",
                    answer: "'How do you say…?', 'Could you repeat that slowly?', and 'That makes sense!'"
                ),
                FlashcardItem(
                    prompt: "Retention trick after today's swap?",
                    answer: "Say 5 sentences aloud describing your day using today's new expressions."
                )
            ]
        case .academics:
            return [
                FlashcardItem(
                    prompt: "First step when stuck on a \(skillName) problem?",
                    answer: "Sketch what the question is asking visually and list known values before computing."
                ),
                FlashcardItem(
                    prompt: "How to check if your answer makes sense?",
                    answer: "Test extreme or zero cases and verify units/signs match expectations."
                ),
                FlashcardItem(
                    prompt: "Feynman check after the session:",
                    answer: "Explain the concept in two plain sentences without looking at notes."
                )
            ]
        case .media:
            return [
                FlashcardItem(
                    prompt: "What separates amateur vs crisp \(skillName)?",
                    answer: "Clean subject framing, intentional lighting direction, and clear audio levels."
                ),
                FlashcardItem(
                    prompt: "Fastest editing rule for storytelling?",
                    answer: "Cut dead air early and match transitions to natural motion or audio beats."
                ),
                FlashcardItem(
                    prompt: "Zero-budget lighting tip?",
                    answer: "Position your subject at 45° to a large window for soft, dimensional light."
                )
            ]
        case .career:
            return [
                FlashcardItem(
                    prompt: "How should you open a talk or pitch in \(skillName)?",
                    answer: "Start with a relatable problem or one surprising question in the first 10 seconds."
                ),
                FlashcardItem(
                    prompt: "Best structure for clear answers?",
                    answer: "Context → Action you took → Measurable result or takeaway."
                ),
                FlashcardItem(
                    prompt: "Delivery habit to practice today:",
                    answer: "Pause silently for 1 full second after key points instead of using filler words."
                )
            ]
        }
    }

    static func generateMilestones(learnSkill: String, teachSkill: String?) -> [SwapMilestone] {
        let learnKeywords = extractFocusKeywords(from: learnSkill)
        let topic = learnKeywords.first ?? learnSkill
        if let teachSkill {
            return [
                SwapMilestone(title: "Align goals & starter files for \(topic)", isDone: false),
                SwapMilestone(title: "Half 1 (20m): Practice \(learnSkill)", isDone: false),
                SwapMilestone(title: "Half 2 (20m): Teach \(teachSkill)", isDone: false),
                SwapMilestone(title: "Complete 3 Swap Studio flashcards", isDone: false)
            ]
        } else {
            return [
                SwapMilestone(title: "Share learning goal for \(topic)", isDone: false),
                SwapMilestone(title: "Guided walkthrough of \(learnSkill)", isDone: false),
                SwapMilestone(title: "Complete 3 Swap Studio flashcards", isDone: false)
            ]
        }
    }
}
