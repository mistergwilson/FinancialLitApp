//
//  SectionSubpages.swift
//  FinancialLitApp
//
//  Created by Admin on 9/24/25.
//

import Foundation
import SwiftUI

// MARK: - Page 0: Full-screen Video

struct SectionVideoPage: View {
    let section: SectionData
    let sectionIndex: Int
    let totalSections: Int
    let score: Int   // kept for API compatibility; not displayed

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                HeroVideoView(
                    title: section.title,
                    videoURLString: section.videoURL,
                    bundledName: section.videoFileName,
                    bundledExt: section.videoFileExt
                )
                .frame(width: proxy.size.width, height: proxy.size.height)
                .clipped()

                VStack {
                    Spacer()
                    SwipeUpHintInline().padding(.bottom, 20)
                }
                .allowsHitTesting(false)
            }
            .ignoresSafeArea()
        }
    }
}

// MARK: - Page 1: Full-screen Vocabulary + Main Ideas + Questions (no section index here)

struct SectionVocabIdeasPage: View {
    let section: SectionData
    let sectionIndex: Int
    let totalSections: Int
    let score: Int   // kept for API compatibility; not displayed

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                LinearGradient(colors: [Color.indigo.opacity(0.18), Color.cyan.opacity(0.18)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
                    .ignoresSafeArea()

                VStack(spacing: 16) {
                    // Header: title only (index removed)
                    Text(section.title)
                        .font(.title2.bold())
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)

                    // Content card
                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(spacing: 14) {
                            GroupBox("Vocabulary") {
                                VocabularyView(items: section.vocab)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }

                            GroupBox("Main Ideas") {
                                VStack(alignment: .leading, spacing: 8) {
                                    ForEach(section.mainIdeas, id: \.self) { idea in
                                        HStack(alignment: .top, spacing: 8) {
                                            Image(systemName: "checkmark.seal.fill")
                                                .foregroundStyle(.green)
                                            Text(idea)
                                                .fixedSize(horizontal: false, vertical: true)
                                                .multilineTextAlignment(.leading)
                                        }
                                    }
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }

                            GroupBox {
                                    VStack(alignment: .leading, spacing: 10) {
                                        ForEach(questionsFor(section: section), id: \.self) { q in
                                            HStack(alignment: .top, spacing: 8) {
                                                Image(systemName: "questionmark.circle.fill")
                                                    .foregroundStyle(.purple)
                                                Text(q)
                                                    .fixedSize(horizontal: false, vertical: true)
                                                    .multilineTextAlignment(.leading)
                                            }
                                        }
                                    }
                                
                                .frame(maxWidth: .infinity, alignment: .leading)
                            } label: {
                                Text("Questions to Consider")
                                    .font(.subheadline.bold())
                            }
                        }
                        .padding(16)
                    }
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
                    .shadow(color: .black.opacity(0.08), radius: 12, y: 6)
                    .padding(.horizontal)

                    Spacer()
                    SwipeUpHintInline().padding(.bottom, 16)
                }
                .frame(width: proxy.size.width, height: proxy.size.height)
            }
        }
    }

    private func questionsFor(section: SectionData) -> [String] {
        switch section.artifactType {
        case .budgetJars:
            return [
                "Which money habit do you already practice—and which one will you try this month?",
                "What short-term money choice today could help or hurt a long-term goal?",
                "If you received $50 unexpectedly, how would you split it among Save, Spend, and Share—and why?"
            ]
        case .needsWants:
            return [
                "When was a time you chose a want over a need (or vice versa)? What was the opportunity cost?",
                "How could you reduce risk when buying something online or in-app?",
                "When might choosing a want be reasonable if your needs are met?"
            ]
        case .goalTimeline:
            return [
                "Name one short-term and one long-term goal. What is the dollar amount and timeline for each?",
                "What 2–3 steps would you plan to reach your long-term goal?",
                "What weekly trade-off are you willing to make to move toward that goal?"
            ]
        case .workValue:
            return [
                "How could unpaid work build skills that help you earn more later?",
                "How do you value your time when choosing between volunteering and a part-time job?",
                "What are ways your résumé could show both paid and unpaid contributions?"
            ]
        case .healthWheel:
            return [
                "Which daily habit (sleep, meals, exercise, screen time) most affects your spending or earning?",
                "Who is in your support system for money decisions, and how might you use that support?",
                "How might stress change your budget—and what guardrails could help?"
            ]
        case .balanceScale:
            return [
                "What’s your current weekly create/consume ratio? What would a healthier ratio look like?",
                "What’s one ‘creation’ activity you could add that builds skills or income?",
                "Where could you cut 30 minutes of low-value consumption this week?"
            ]
        case .scrollSpend:
            return [
                "How did a recent post make you feel—and did that emotion push you to spend?",
                "What signals tell you a post is sponsored or an ad?",
                "What rule (e.g., 24-hour wait, wish list) could help you avoid impulse buys?"
            ]
        case .conversationSim:
            return [
                "How would you explain a budget limit to a friend without hurting the relationship?",
                "What phrases show respect and transparency during a money talk?",
                "When should you ask for help with money—and who would you ask?"
            ]
        }
    }
}

// MARK: - Page 2: Full-screen Lab (no section index here)

struct SectionLabPage: View {
    let section: SectionData
    let sectionIndex: Int
    let totalSections: Int
    let score: Int   // kept for API compatibility; not displayed

    var body: some View {
        FullScreenLabContainer(
            title: engagingTitle(for: section.artifactType),
            artifactType: section.artifactType,
            showInstructionsByDefault: true
        )
        .ignoresSafeArea()
    }

    private func engagingTitle(for type: ArtifactType) -> String {
        switch type {
        case .budgetJars:      return "Hands-On Lab: Build Your Budget"
        case .needsWants:      return "Challenge: Needs vs. Wants"
        case .goalTimeline:    return "Workshop: Goal Timeline"
        case .workValue:       return "Activity: Work Value Match"
        case .healthWheel:     return "Spin Lab: Health & Money"
        case .balanceScale:    return "Lab: Create vs. Consume"
        case .scrollSpend:     return "Simulator: Scroll & Spend"
        case .conversationSim: return "Role-Play: Money Talk"
        }
    }
}

// MARK: - Page 3: Full-screen Quiz + Cliffhanger (no section index here)

struct SectionQuizPage: View {
    let section: SectionData
    let sectionIndex: Int
    let totalSections: Int
    let score: Int   // kept for API compatibility; not displayed
    let onAnswer: (Bool) -> Void

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                LinearGradient(colors: [Color.purple.opacity(0.18), Color.pink.opacity(0.18)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
                    .ignoresSafeArea()

                VStack(spacing: 16) {
                    // Header: title only (index removed)
                    Text(section.title)
                        .font(.title2.bold())
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)

                    // Quiz card
                    GroupBox("Quick Quiz") {
                        QuizView(questions: section.quiz, onAnswer: onAnswer)
                    }
                    .padding(.horizontal)

                    // Cliffhanger
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: "bolt.heart.fill")
                                .font(.title3)
                                .foregroundColor(.white)
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Next Up")
                                    .font(.footnote.bold())
                                    .foregroundColor(.white.opacity(0.9))
                                Text(section.cliffhanger)
                                    .font(.callout)
                                    .foregroundColor(.white)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .multilineTextAlignment(.leading)
                            }
                            Spacer()
                        }
                        .padding(14)
                        .background(
                            LinearGradient(colors: [Color.indigo, Color.purple],
                                           startPoint: .topLeading, endPoint: .bottomTrailing)
                                .cornerRadius(14)
                        )
                        .shadow(color: .purple.opacity(0.25), radius: 8, y: 4)

                        SwipeUpHintInline()
                    }
                    .padding(.horizontal)

                    Spacer(minLength: 6)
                }
                .frame(width: proxy.size.width, height: proxy.size.height)
                .padding(.bottom, 12)
            }
        }
    }
}

// MARK: - Small reusable swipe hint

private struct SwipeUpHintInline: View {
    @State private var pulse = false
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "arrow.up.circle.fill").font(.title2)
            Text("Swipe up for the next part").font(.footnote.bold())
        }
        .foregroundColor(.white)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial, in: Capsule())
        .opacity(pulse ? 1 : 0.4)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) { pulse = true }
        }
        .accessibilityLabel("Swipe up for the next part")
    }
}
