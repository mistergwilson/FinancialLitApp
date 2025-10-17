//
//  Glossary.swift
//  FinancialLitApp
//
//  Created by Admin on 9/24/25.
//

import Foundation
import SwiftUI

struct GlossaryEntry: Identifiable, Hashable {
    let id = UUID()
    let term: String
    let definition: String
    let example: String?
}

enum Glossary {
    // Lowercased keys for case-insensitive lookup.
    private static let map: [String: GlossaryEntry] = {
        let entries: [GlossaryEntry] = [
            // Unit 1 terms
            .init(term: "Personal Finance",
                  definition: "All the money choices you make for your life—earning, saving, spending, borrowing, and protecting your money.",
                  example: "Choosing to save part of a paycheck for a phone upgrade."),
            .init(term: "Budget",
                  definition: "A plan for how you’ll use your money over a period of time.",
                  example: "Setting $10/week for snacks and $15/week for savings."),
            .init(term: "Savings",
                  definition: "Money you set aside for future needs or emergencies.",
                  example: "Keeping $200 as an emergency fund."),
            .init(term: "Opportunity Cost",
                  definition: "What you give up when you choose one option over another.",
                  example: "Buying a hoodie now means you can’t use that money for concert tickets."),
            .init(term: "Needs vs. Wants",
                  definition: "Needs are essential for living and learning; wants are nice-to-have extras.",
                  example: "Internet for school = need; new game skin = want."),
            .init(term: "Risk",
                  definition: "The chance that the result will be different from what you expect—sometimes worse.",
                  example: "Spending all your cash leaves no cushion for a surprise expense."),
            .init(term: "Short-Term Goal",
                  definition: "A goal you can reach within about a year.",
                  example: "Saving $120 for a concert ticket in 3 months."),
            .init(term: "Long-Term Goal",
                  definition: "A goal that usually takes more than a year.",
                  example: "Saving for a used car or college."),
            .init(term: "Financial Planning",
                  definition: "Making a step-by-step money plan to reach your goals.",
                  example: "Setting a monthly savings target and tracking progress."),
            .init(term: "Wages",
                  definition: "Money you earn from work (hourly pay or salary).",
                  example: "Getting paid $15 per hour at a part-time job."),
            .init(term: "Volunteer Work",
                  definition: "Unpaid work that helps others or your community.",
                  example: "Serving at a food bank or tutoring."),
            .init(term: "Value",
                  definition: "The benefit or usefulness something gives you—can be money or social impact.",
                  example: "Volunteering gives social value and experience."),
            .init(term: "Well-being",
                  definition: "Your overall health and happiness, which affects your money decisions.",
                  example: "Good sleep helps you perform better at work."),
            .init(term: "Stress",
                  definition: "Your body’s response to pressure; it can lead to impulse spending.",
                  example: "Buying takeout when you’re stressed instead of cooking."),
            .init(term: "Support System",
                  definition: "People who can help you with advice, rides, or encouragement.",
                  example: "A friend who shares rides so you both save money."),
            .init(term: "Creation",
                  definition: "Doing things that build skills, assets, or income.",
                  example: "Selling art prints or coding a small app."),
            .init(term: "Consumption",
                  definition: "Using goods, services, and media that cost time or money.",
                  example: "Streaming shows, buying snacks, scrolling a feed."),
            .init(term: "Balance",
                  definition: "A healthy mix of creation and consumption that fits your goals.",
                  example: "Making videos 3 hrs/wk and watching 5 hrs/wk."),
            .init(term: "Advertising",
                  definition: "Messages designed to persuade you to buy or do something.",
                  example: "An influencer’s sponsored post for shoes."),
            .init(term: "Influence",
                  definition: "How people or media affect your choices and habits.",
                  example: "Buying a product after seeing a creator use it."),
            .init(term: "Trends",
                  definition: "What’s popular right now and spreads quickly online.",
                  example: "A trending style that raises demand and prices."),
            .init(term: "Communication",
                  definition: "Sharing information clearly and listening to others.",
                  example: "Explaining your budget to a friend when planning a hangout."),
            .init(term: "Respect",
                  definition: "Treating other people’s views and limits as important.",
                  example: "Agreeing on a price range everyone can afford."),
            .init(term: "Transparency",
                  definition: "Being open and honest about costs, limits, and goals.",
                  example: "Telling your group you can spend $15, not $30."),
        ]
        return Dictionary(uniqueKeysWithValues: entries.map { ($0.term.lowercased(), $0) })
    }()

    static func entry(for term: String) -> GlossaryEntry? {
        map[term.lowercased()]
    }
}
