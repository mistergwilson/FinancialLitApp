import SwiftUI

struct QuizQuestion: Identifiable, Hashable {
    let id = UUID()
    let question: String
    let options: [String]
    let correctIndex: Int
}

enum ArtifactType: String, Codable {
    case budgetJars
    case needsWants
    case goalTimeline
    case workValue
    case healthWheel
    case balanceScale
    case scrollSpend
    case conversationSim
}

struct SectionData: Identifiable {
    let id = UUID()
    let title: String
    let vocab: [String]
    let mainIdeas: [String]

    // ✅ New video fields (used by SectionPage.swift → HeroVideoView)
    let videoURL: String?        // e.g. "https://example.com/lesson1.mp4"
    let videoFileName: String?   // e.g. "lesson1"
    let videoFileExt: String?    // e.g. "mp4"

    let artifactType: ArtifactType
    let quiz: [QuizQuestion]
    let cliffhanger: String
}

final class UnitViewModel: ObservableObject {
    @Published var sections: [SectionData] = UnitContent.sampleSections
    @Published var currentIndex: Int = 0
    @Published var totalScore: Int = 0

    var isLastSection: Bool { currentIndex >= sections.count - 1 }
}

enum UnitContent {
    // Demo video (replace with your own)
    static let demo = "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4"

    static let sampleSections: [SectionData] = [
        SectionData(
            title: "What is Personal Finance?",
            vocab: ["Personal Finance", "Budget", "Savings"],
            mainIdeas: [
                "Personal finance is managing your money decisions.",
                "It includes budgeting, saving, and spending wisely.",
                "Good financial habits help you reach life goals."
            ],
            videoURL: nil, videoFileName: "pfvideo1", videoFileExt: "mp4",
            artifactType: .budgetJars,
            quiz: [
                QuizQuestion(question: "What is personal finance?",
                             options: ["Managing money", "Playing games", "Taking tests"], correctIndex: 0),
                QuizQuestion(question: "Which is part of personal finance?",
                             options: ["Budgeting", "Flying", "Gaming"], correctIndex: 0)
            ],
            cliffhanger: "But what makes a good financial decision? Let’s explore that next..."
        ),
        SectionData(
            title: "Principles of Financial Decision-Making",
            vocab: ["Opportunity Cost", "Needs vs. Wants", "Risk"],
            mainIdeas: [
                "Every choice has trade-offs, called opportunity costs.",
                "Needs should come before wants when spending.",
                "Smart decisions balance risk and reward."
            ],
            videoURL: nil, videoFileName: "pfvideo2", videoFileExt: "mp4",
            artifactType: .needsWants,
            quiz: [
                QuizQuestion(question: "What is opportunity cost?",
                             options: ["The price you pay for choosing", "A free reward", "A shopping coupon"], correctIndex: 0),
                QuizQuestion(question: "Which comes first in spending?",
                             options: ["Wants", "Needs", "Random choices"], correctIndex: 1)
            ],
            cliffhanger: "But how does money connect to your dreams and goals? Let’s find out..."
        ),
        SectionData(
            title: "Personal Finance and Life Goals",
            vocab: ["Short-Term Goal", "Long-Term Goal", "Financial Planning"],
            mainIdeas: [
                "Personal finance supports reaching life goals like college, travel, or buying a car.",
                "Short-term goals are within a year; long-term goals take more time.",
                "Financial planning is the roadmap to success."
            ],
            videoURL: demo, videoFileName: nil, videoFileExt: nil,
            artifactType: .goalTimeline,
            quiz: [
                QuizQuestion(question: "Which is a short-term goal?",
                             options: ["Saving for a movie ticket", "Buying a house", "Retirement"], correctIndex: 0),
                QuizQuestion(question: "What helps connect goals to money?",
                             options: ["Financial planning", "Guessing", "Ignoring money"], correctIndex: 0)
            ],
            cliffhanger: "But is money only about paid work? Let’s compare..."
        ),
        SectionData(
            title: "Paid vs Unpaid Work",
            vocab: ["Wages", "Volunteer Work", "Value"],
            mainIdeas: [
                "Paid work provides income that supports financial stability.",
                "Unpaid work, like volunteering or caregiving, creates value in other ways.",
                "Both contribute to personal growth and community health."
            ],
            videoURL: demo, videoFileName: nil, videoFileExt: nil,
            artifactType: .workValue,
            quiz: [
                QuizQuestion(question: "Which type of work pays wages?",
                             options: ["Paid work", "Unpaid work", "Neither"], correctIndex: 0),
                QuizQuestion(question: "Why is unpaid work important?",
                             options: ["It builds community value", "It brings no benefits", "It wastes time"], correctIndex: 0)
            ],
            cliffhanger: "But what about your health and relationships—how do they affect money?"
        ),
        SectionData(
            title: "Health, Relationships, and Financial Health",
            vocab: ["Well-being", "Stress", "Support System"],
            mainIdeas: [
                "Physical and mental health affect your ability to work and earn.",
                "Strong relationships provide support during financial stress.",
                "Healthy living helps avoid costly medical expenses."
            ],
            videoURL: demo, videoFileName: nil, videoFileExt: nil,
            artifactType: .healthWheel,
            quiz: [
                QuizQuestion(question: "How does health affect finances?",
                             options: ["Impacts ability to work", "No effect", "Always increases money"], correctIndex: 0),
                QuizQuestion(question: "Why are strong relationships important?",
                             options: ["Support during challenges", "They guarantee money", "They prevent taxes"], correctIndex: 0)
            ],
            cliffhanger: "But finances aren’t just about survival—they’re also about balance."
        ),
        SectionData(
            title: "Balance Between Creation and Consumption",
            vocab: ["Creation", "Consumption", "Balance"],
            mainIdeas: [
                "Creation means producing or building value, like art or a business.",
                "Consumption is using resources, like buying goods or entertainment.",
                "A healthy balance leads to financial and personal growth."
            ],
            videoURL: demo, videoFileName: nil, videoFileExt: nil,
            artifactType: .balanceScale,
            quiz: [
                QuizQuestion(question: "What does creation mean?",
                             options: ["Producing value", "Buying goods", "Watching TV"], correctIndex: 0),
                QuizQuestion(question: "What is needed between creation and consumption?",
                             options: ["Balance", "More consumption", "Only creation"], correctIndex: 0)
            ],
            cliffhanger: "But in today’s world, what shapes our consumption the most? Social media."
        ),
        SectionData(
            title: "Impact of Social Media on Consumption",
            vocab: ["Advertising", "Influence", "Trends"],
            mainIdeas: [
                "Social media influences spending habits through ads and influencers.",
                "It can lead to overspending by encouraging comparison.",
                "Awareness helps resist unhealthy financial choices."
            ],
            videoURL: demo, videoFileName: nil, videoFileExt: nil,
            artifactType: .scrollSpend,
            quiz: [
                QuizQuestion(question: "How does social media impact spending?",
                             options: ["Influences habits", "No effect", "Always saves money"], correctIndex: 0),
                QuizQuestion(question: "Why can social media cause overspending?",
                             options: ["Comparison pressure", "It teaches saving", "It blocks ads"], correctIndex: 0)
            ],
            cliffhanger: "But how do we actually talk about money with others? Let’s practice..."
        ),
        SectionData(
            title: "Discussing Financial Matters",
            vocab: ["Communication", "Respect", "Transparency"],
            mainIdeas: [
                "Talking about money reduces stress and builds trust.",
                "Respectful discussions lead to better decisions.",
                "Clear communication avoids misunderstandings."
            ],
            videoURL: demo, videoFileName: nil, videoFileExt: nil,
            artifactType: .conversationSim,
            quiz: [
                QuizQuestion(question: "Why is communication about money important?",
                             options: ["Builds trust", "It is useless", "Causes stress"], correctIndex: 0),
                QuizQuestion(question: "What should financial discussions include?",
                             options: ["Respect", "Transparency", "Both"], correctIndex: 2)
            ],
            cliffhanger: "Great job finishing Unit 1! Get ready for more advanced financial skills next."
        )
    ]
}
