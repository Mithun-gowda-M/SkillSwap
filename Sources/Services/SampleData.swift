import Foundation

enum SampleData {
    static let starterProfile = StudentProfile(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111111")!,
        name: "Alex Rivera",
        major: "Computer Science",
        year: "Sophomore",
        university: "State University",
        avatarColorName: "indigo",
        bio: "Learning design & music on a student budget! Happy to help anyone build their first iOS screen or debug Python assignments.",
        teachingSkills: [
            SkillOffering(
                name: "SwiftUI Basics",
                category: .coding,
                proficiency: .intermediate,
                sessionOverview: "Build clean layouts, navigation, and animations from scratch in 45 minutes.",
                sampleTopics: ["VStack / HStack Layouts", "State & Bindings", "Custom Cards & Lists"]
            ),
            SkillOffering(
                name: "Python Debugging",
                category: .coding,
                proficiency: .peerMentor,
                sessionOverview: "Practical walkthrough of loops, dictionaries, and fixing common assignment bugs.",
                sampleTopics: ["Reading Tracebacks", "Lists & Dictionaries", "Clean Functions"]
            )
        ],
        learningGoals: [
            LearningGoal(
                skillName: "Figma UI Design",
                category: .design,
                whyLearning: "Want to design cleaner app prototypes before coding them."
            ),
            LearningGoal(
                skillName: "Acoustic Guitar",
                category: .music,
                whyLearning: "Always wanted to learn basic chords without paying for lessons."
            ),
            LearningGoal(
                skillName: "Spanish Conversation",
                category: .languages,
                whyLearning: "Preparing for a summer study-abroad exchange."
            )
        ],
        availability: ["Tue 4–6 PM", "Thu 3–5 PM", "Sat 11 AM–1 PM"],
        preferredFormats: [.campusLibrary, .videoCall],
        rating: 4.9,
        completedSwapsCount: 4,
        endorsements: [
            "Explained SwiftUI state so clearly!",
            "Super patient with my first Python project."
        ]
    )

    static let peers: [StudentProfile] = [
        StudentProfile(
            id: UUID(uuidString: "22222222-2222-2222-2222-222222222222")!,
            name: "Maya Lin",
            major: "Interaction Design",
            year: "Junior",
            university: "State University",
            avatarColorName: "pink",
            bio: "Design major turning ideas into prototypes. Looking for a coding buddy to help me bring my app concepts to life in SwiftUI!",
            teachingSkills: [
                SkillOffering(
                    name: "Figma UI Design",
                    category: .design,
                    proficiency: .advanced,
                    sessionOverview: "Auto-layout, component libraries, and mobile spacing rules you can apply immediately.",
                    sampleTopics: ["Auto Layout Mastery", "Color & Type Hierarchy", "Clickable Prototypes"]
                ),
                SkillOffering(
                    name: "Poster & Slide Design",
                    category: .design,
                    proficiency: .peerMentor,
                    sessionOverview: "Make hackathon pitch decks and class presentations look crisp in 30 minutes.",
                    sampleTopics: ["Visual Balance", "Typography Pairing", "Icon Systems"]
                )
            ],
            learningGoals: [
                LearningGoal(
                    skillName: "SwiftUI Basics",
                    category: .coding,
                    whyLearning: "Want to code my own design portfolio app."
                ),
                LearningGoal(
                    skillName: "Public Speaking",
                    category: .career,
                    whyLearning: "Pitching at our campus design showcase next month."
                )
            ],
            availability: ["Tue 4–6 PM", "Wed 5–7 PM", "Sat Morning"],
            preferredFormats: [.studentCafe, .campusLibrary, .videoCall],
            rating: 5.0,
            completedSwapsCount: 9,
            verificationTier: .topMentor,
            endorsements: [
                "Transformed my app screens in one session!",
                "Super organized and shares great Figma templates."
            ]
        ),
        StudentProfile(
            id: UUID(uuidString: "33333333-3333-3333-3333-333333333333")!,
            name: "Mateo Silva",
            major: "Music & Economics",
            year: "Senior",
            university: "State University",
            avatarColorName: "orange",
            bio: "Played guitar for 7 years and native Spanish speaker. Trying to automate my econ research datasets with Python!",
            teachingSkills: [
                SkillOffering(
                    name: "Acoustic Guitar",
                    category: .music,
                    proficiency: .advanced,
                    sessionOverview: "Go from zero to playing your first 4-chord song with smooth strumming.",
                    sampleTopics: ["Open Chords (G, C, D, Em)", "Strumming Rhythm", "Finger Placement Tips"]
                ),
                SkillOffering(
                    name: "Spanish Conversation",
                    category: .languages,
                    proficiency: .advanced,
                    sessionOverview: "Relaxed everyday speaking practice with gentle pronunciation feedback.",
                    sampleTopics: ["Travel & Campus Phrases", "Listening Flow", "Common Idioms"]
                )
            ],
            learningGoals: [
                LearningGoal(
                    skillName: "Python Debugging",
                    category: .coding,
                    whyLearning: "Need help cleaning CSV files for my senior thesis."
                ),
                LearningGoal(
                    skillName: "Video Editing",
                    category: .media,
                    whyLearning: "Recording acoustic covers for a campus showcase."
                )
            ],
            availability: ["Mon 3–5 PM", "Thu 3–5 PM", "Sun Afternoon"],
            preferredFormats: [.studyLounge, .campusLibrary, .videoCall],
            rating: 4.9,
            completedSwapsCount: 12,
            verificationTier: .peerEndorsed,
            endorsements: [
                "Learned my first song in 40 minutes!",
                "Zero pressure Spanish practice—really boosted my confidence."
            ]
        ),
        StudentProfile(
            id: UUID(uuidString: "44444444-4444-4444-4444-444444444444")!,
            name: "Priya Nair",
            major: "Applied Mathematics",
            year: "Junior",
            university: "State University",
            avatarColorName: "blue",
            bio: "Math peer tutor who loves making tough calculus concepts intuitive. Hoping to pick up UI design or photography!",
            teachingSkills: [
                SkillOffering(
                    name: "Calculus II & Integrals",
                    category: .academics,
                    proficiency: .advanced,
                    sessionOverview: "Step-by-step intuition for integration by parts, series, and exam prep.",
                    sampleTopics: ["Integration Tricks", "Taylor Series Intuition", "Practice Problem Walkthrough"]
                ),
                SkillOffering(
                    name: "Linear Algebra",
                    category: .academics,
                    proficiency: .peerMentor,
                    sessionOverview: "Visualize matrices, eigenvalues, and vector spaces without rote memorization.",
                    sampleTopics: ["Matrix Transformations", "Eigenvalues Visually", "Solving Systems Fast"]
                )
            ],
            learningGoals: [
                LearningGoal(
                    skillName: "Figma UI Design",
                    category: .design,
                    whyLearning: "Joining a student hackathon team as a designer/analyst."
                ),
                LearningGoal(
                    skillName: "Portrait Photography",
                    category: .media,
                    whyLearning: "Want to take better club event photos."
                )
            ],
            availability: ["Tue 2–4 PM", "Fri 1–4 PM"],
            preferredFormats: [.campusLibrary, .videoCall],
            rating: 4.95,
            completedSwapsCount: 14,
            verificationTier: .topMentor,
            endorsements: [
                "Saved my midterm grade—everything finally clicked.",
                "Best visual math explanations on campus."
            ]
        ),
        StudentProfile(
            id: UUID(uuidString: "55555555-5555-5555-5555-555555555555")!,
            name: "Jordan Brooks",
            major: "Film & Media Studies",
            year: "Junior",
            university: "State University",
            avatarColorName: "purple",
            bio: "Student filmmaker editing shorts on a budget. Would love to learn SwiftUI or basic coding for interactive storytelling!",
            teachingSkills: [
                SkillOffering(
                    name: "Video Editing",
                    category: .media,
                    proficiency: .advanced,
                    sessionOverview: "Pacing, clean cuts, audio leveling, and color basics in free editors.",
                    sampleTopics: ["Story Pacing & B-Roll", "Audio Ducking", "Fast Keyboard Workflow"]
                ),
                SkillOffering(
                    name: "Portrait Photography",
                    category: .media,
                    proficiency: .intermediate,
                    sessionOverview: "Shoot great portraits using only natural window light and your phone.",
                    sampleTopics: ["Framing & Rule of Thirds", "Natural Lighting", "Quick Color Grading"]
                )
            ],
            learningGoals: [
                LearningGoal(
                    skillName: "SwiftUI Basics",
                    category: .coding,
                    whyLearning: "Building a creative interactive story app."
                ),
                LearningGoal(
                    skillName: "Spanish Conversation",
                    category: .languages,
                    whyLearning: "Collaborating with international film students."
                )
            ],
            availability: ["Wed 2–5 PM", "Sat 11 AM–1 PM"],
            preferredFormats: [.studentCafe, .studyLounge],
            rating: 4.8,
            completedSwapsCount: 7,
            endorsements: [
                "My club promo video looked 10x sharper after one session!"
            ]
        ),
        StudentProfile(
            id: UUID(uuidString: "66666666-6666-6666-6666-666666666666")!,
            name: "Chloe Park",
            major: "Communications",
            year: "Senior",
            university: "State University",
            avatarColorName: "mint",
            bio: "Debate team captain & writing center fellow. Can coach you through presentations, essays, or interview storytelling!",
            teachingSkills: [
                SkillOffering(
                    name: "Public Speaking",
                    category: .career,
                    proficiency: .advanced,
                    sessionOverview: "Beat stage fright and structure clear, memorable 3-minute talks.",
                    sampleTopics: ["Opening Hooks", "Vocal Pacing", "Q&A Confidence"]
                ),
                SkillOffering(
                    name: "Essay & Resume Polish",
                    category: .career,
                    proficiency: .peerMentor,
                    sessionOverview: "Turn rough drafts into tight, persuasive writing with actionable edits.",
                    sampleTopics: ["Stronger Thesis Statements", "Action-Oriented Bullets", "Cutting Fluff"]
                )
            ],
            learningGoals: [
                LearningGoal(
                    skillName: "Python Debugging",
                    category: .coding,
                    whyLearning: "Taking an intro data journalism course."
                ),
                LearningGoal(
                    skillName: "Acoustic Guitar",
                    category: .music,
                    whyLearning: "Need a relaxing creative hobby off screens."
                )
            ],
            availability: ["Mon 4–6 PM", "Thu 2–4 PM", "Fri Morning"],
            preferredFormats: [.campusLibrary, .studentCafe, .videoCall],
            rating: 4.9,
            completedSwapsCount: 11,
            endorsements: [
                "Practiced my internship pitch with Chloe and felt so calm!"
            ]
        ),
        StudentProfile(
            id: UUID(uuidString: "77777777-7777-7777-7777-777777777777")!,
            name: "Noah Takahashi",
            major: "Data Science",
            year: "Grad Student",
            university: "State University",
            avatarColorName: "teal",
            bio: "Teaching assistant for intro stats and Japanese exchange mentor. Always down to trade tech or language skills!",
            teachingSkills: [
                SkillOffering(
                    name: "Japanese Basics",
                    category: .languages,
                    proficiency: .advanced,
                    sessionOverview: "Master Hiragana essentials, greetings, and natural travel phrases.",
                    sampleTopics: ["Survival Phrases", "Hiragana Shortcuts", "Polite vs Casual"]
                ),
                SkillOffering(
                    name: "SQL & Data Charts",
                    category: .coding,
                    proficiency: .advanced,
                    sessionOverview: "Query real datasets with SELECT, JOIN, and turn tables into clear charts.",
                    sampleTopics: ["Filtering & Grouping", "Table Joins", "Choosing the Right Chart"]
                )
            ],
            learningGoals: [
                LearningGoal(
                    skillName: "SwiftUI Basics",
                    category: .coding,
                    whyLearning: "Want to visualize my fitness stats on iOS."
                ),
                LearningGoal(
                    skillName: "Public Speaking",
                    category: .career,
                    whyLearning: "Preparing my thesis defense slides."
                )
            ],
            availability: ["Tue 5–7 PM", "Thu 4–6 PM", "Sat Afternoon"],
            preferredFormats: [.videoCall, .campusLibrary],
            rating: 4.85,
            completedSwapsCount: 8,
            endorsements: [
                "SQL joins finally made sense in 25 minutes!"
            ]
        )
    ]

    static let initialSwaps: [SkillSwapSession] = [
        SkillSwapSession(
            id: UUID(uuidString: "aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa")!,
            peerId: UUID(uuidString: "22222222-2222-2222-2222-222222222222")!,
            peerName: "Maya Lin",
            peerMajor: "Interaction Design",
            peerAvatarColorName: "pink",
            skillToLearn: "Figma UI Design",
            skillToLearnCategory: .design,
            skillToTeach: "SwiftUI Basics",
            swapType: .mutual,
            status: .active,
            scheduledSlot: "Thu 3:30 PM",
            format: .studentCafe,
            introNote: "Excited to trade SwiftUI layout tips for your Figma Auto Layout walkthrough!",
            milestones: [
                SwapMilestone(title: "Share starter Figma file & Xcode snippet", isDone: true),
                SwapMilestone(title: "25-min Figma Auto Layout session", isDone: false),
                SwapMilestone(title: "25-min SwiftUI NavigationStack build", isDone: false)
            ],
            messages: [
                SwapMessage(
                    senderIsMe: false,
                    senderName: "Maya Lin",
                    text: "Hey Alex! Looking forward to Thursday. Bring whatever screen sketch you want to polish!",
                    timestampLabel: "10:15 AM"
                ),
                SwapMessage(
                    senderIsMe: true,
                    senderName: "Alex Rivera",
                    text: "Awesome! I also put together a quick SwiftUI card starter for your portfolio.",
                    timestampLabel: "10:22 AM"
                )
            ],
            flashcards: LessonPlanner.buildFlashcards(
                skillName: "Figma UI Design",
                overview: "Auto-layout, component libraries, and mobile spacing rules.",
                category: .design
            )
        ),
        SkillSwapSession(
            id: UUID(uuidString: "bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb")!,
            peerId: UUID(uuidString: "33333333-3333-3333-3333-333333333333")!,
            peerName: "Mateo Silva",
            peerMajor: "Music & Economics",
            peerAvatarColorName: "orange",
            skillToLearn: "Acoustic Guitar",
            skillToLearnCategory: .music,
            skillToTeach: "Python Debugging",
            swapType: .mutual,
            status: .pendingIncoming,
            scheduledSlot: "Sat 11:30 AM",
            format: .studyLounge,
            introNote: "Hey! I have an extra acoustic guitar you can borrow during our session if you can help me debug my econ CSV script.",
            milestones: [
                SwapMilestone(title: "Bring spare guitar & CSV script", isDone: false),
                SwapMilestone(title: "Learn 4 open guitar chords", isDone: false),
                SwapMilestone(title: "Debug Python data parser", isDone: false)
            ],
            messages: [
                SwapMessage(
                    senderIsMe: false,
                    senderName: "Mateo Silva",
                    text: "Sent you a mutual swap request for Saturday morning!",
                    timestampLabel: "Yesterday"
                )
            ]
        ),
        SkillSwapSession(
            id: UUID(uuidString: "cccccccc-cccc-cccc-cccc-cccccccccccc")!,
            peerId: UUID(uuidString: "66666666-6666-6666-6666-666666666666")!,
            peerName: "Chloe Park",
            peerMajor: "Communications",
            peerAvatarColorName: "mint",
            skillToLearn: "Essay & Resume Polish",
            skillToLearnCategory: .career,
            skillToTeach: "Python Debugging",
            swapType: .mutual,
            status: .completed,
            scheduledSlot: "Last Tuesday",
            format: .campusLibrary,
            introNote: "Traded internship resume review for intro Python loop exercises.",
            milestones: [
                SwapMilestone(title: "Review 1-page resume draft", isDone: true),
                SwapMilestone(title: "Practice Python dictionary drills", isDone: true)
            ],
            messages: [
                SwapMessage(
                    senderIsMe: false,
                    senderName: "Chloe Park",
                    text: "Thanks for the Python help—I passed my lab quiz!",
                    timestampLabel: "Tue"
                )
            ],
            behavioralTags: ["Confidence Builder", "Hands-On Practice"],
            endorsementLeft: "Chloe sharpened my resume bullets in 20 minutes flat!"
        )
    ]

    static let initialHelpBoard: [HelpRequestPost] = [
        HelpRequestPost(
            id: UUID(),
            authorName: "Priya Nair",
            authorMajor: "Applied Math",
            authorColorName: "blue",
            neededSkill: "Figma Prototyping",
            category: .design,
            offeredSkill: "Calculus II / Linear Algebra",
            urgencyLabel: "Before Hackathon",
            details: "Need a 30-min crash course on linking screens in Figma. Happy to tutor Calc II or Linear Algebra in exchange!",
            isRespondedByMe: false,
            isPostedByMe: false
        ),
        HelpRequestPost(
            id: UUID(),
            authorName: "Jordan Brooks",
            authorMajor: "Film & Media",
            authorColorName: "purple",
            neededSkill: "SwiftUI Animations",
            category: .coding,
            offeredSkill: "Video Editing or Portrait Tips",
            urgencyLabel: "This Weekend",
            details: "Building an interactive story prototype and want help with smooth spring transitions.",
            isRespondedByMe: false,
            isPostedByMe: false
        ),
        HelpRequestPost(
            id: UUID(),
            authorName: "Noah Takahashi",
            authorMajor: "Data Science",
            authorColorName: "teal",
            neededSkill: "3-Min Pitch Feedback",
            category: .career,
            offeredSkill: "SQL Queries or Japanese",
            urgencyLabel: "Next Week",
            details: "Looking for a peer to time my research presentation and give honest clarity feedback.",
            isRespondedByMe: false,
            isPostedByMe: false
        ),
        HelpRequestPost(
            id: UUID(),
            authorName: "Mateo Silva",
            authorMajor: "Music & Econ",
            authorColorName: "orange",
            neededSkill: "Python CSV Cleanup",
            category: .coding,
            offeredSkill: "Guitar or Spanish Chat",
            urgencyLabel: "By Friday",
            details: "My pandas script keeps throwing a KeyError on column headers—would love 20 mins of debugging help!",
            isRespondedByMe: false,
            isPostedByMe: false
        )
    ]

    static let initialTransactions: [CreditTransaction] = [
        CreditTransaction(
            id: UUID(),
            title: "Welcome Starter Credits",
            subtitle: "Zero-cost student onboarding gift",
            delta: 3,
            dateLabel: "Starter"
        ),
        CreditTransaction(
            id: UUID(),
            title: "Taught Python Debugging",
            subtitle: "Mutual swap with Chloe Park",
            delta: 1,
            dateLabel: "Last Tue"
        ),
        CreditTransaction(
            id: UUID(),
            title: "Learned Portrait Photography",
            subtitle: "Credit swap with Jordan Brooks",
            delta: -1,
            dateLabel: "2w ago"
        )
    ]

    static let suggestedSkillChips: [(String, SkillCategory)] = [
        ("SwiftUI Basics", .coding),
        ("Python Debugging", .coding),
        ("Figma UI Design", .design),
        ("Acoustic Guitar", .music),
        ("Spanish Conversation", .languages),
        ("Calculus II", .academics),
        ("Video Editing", .media),
        ("Public Speaking", .career),
        ("Japanese Basics", .languages),
        ("SQL & Data Charts", .coding)
    ]

    static let initialSkillJams: [SkillJamCircle] = [
        SkillJamCircle(
            title: "Design-to-SwiftUI Portfolio Jam",
            hostName: "Maya Lin",
            hostMajor: "Interaction Design",
            hostColorName: "pink",
            category: .design,
            format: .studentCafe,
            timeLabel: "Thu 5:30 PM",
            maxSeats: 6,
            takenSeats: 4,
            isJoined: false,
            summary: "Bring a rough app idea—sketch it in Figma during the first 25 mins, then pair up to prototype it in SwiftUI.",
            agenda: ["10m: Layout critique", "20m: Figma Auto Layout sprint", "20m: SwiftUI live build"]
        ),
        SkillJamCircle(
            title: "Acoustic Campfire Chords Circle",
            hostName: "Mateo Silva",
            hostMajor: "Music & Economics",
            hostColorName: "orange",
            category: .music,
            format: .studyLounge,
            timeLabel: "Sat 2:00 PM",
            maxSeats: 8,
            takenSeats: 5,
            isJoined: false,
            summary: "Beginner-friendly group session covering 4 universal chords—spare guitars provided!",
            agenda: ["10m: Tuning & posture", "25m: G-C-D-Em transitions", "15m: Group sing-along"]
        ),
        SkillJamCircle(
            title: "Calculus II Exam Survival Lab",
            hostName: "Priya Nair",
            hostMajor: "Applied Mathematics",
            hostColorName: "blue",
            category: .academics,
            format: .campusLibrary,
            timeLabel: "Fri 3:00 PM",
            maxSeats: 10,
            takenSeats: 7,
            isJoined: false,
            summary: "Visual intuition for integration by parts and Taylor series—no boring memorization.",
            agenda: ["15m: Integration patterns", "20m: Whiteboard drills", "15m: Mock quiz review"]
        ),
        SkillJamCircle(
            title: "3-Minute Hackathon Pitch Clinic",
            hostName: "Chloe Park",
            hostMajor: "Communications",
            hostColorName: "mint",
            category: .career,
            format: .videoCall,
            timeLabel: "Sun 6:00 PM",
            maxSeats: 6,
            takenSeats: 3,
            isJoined: true,
            summary: "Practice your demo story in front of supportive peers and sharpen your opening hook.",
            agenda: ["10m: Hook frameworks", "30m: Live 3-min pitches", "10m: Peer feedback"]
        )
    ]

    static let initialRippleChain: [RippleLink] = [
        RippleLink(
            fromName: "Alex Rivera",
            toName: "Chloe Park",
            skillName: "Python Debugging",
            category: .coding,
            stepLabel: "Step 1"
        ),
        RippleLink(
            fromName: "Chloe Park",
            toName: "Noah Takahashi",
            skillName: "Thesis Pitch Polish",
            category: .career,
            stepLabel: "Step 2"
        ),
        RippleLink(
            fromName: "Noah Takahashi",
            toName: "Priya Nair",
            skillName: "SQL Data Charts",
            category: .coding,
            stepLabel: "Step 3"
        ),
        RippleLink(
            fromName: "Priya Nair",
            toName: "Mateo Silva",
            skillName: "Regression Math",
            category: .academics,
            stepLabel: "Step 4"
        )
    ]
}
