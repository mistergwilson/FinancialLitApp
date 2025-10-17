//
//  ArtifactInstructions.swift
//  FinancialLitApp
//
//  Created by Admin on 9/22/25.
//

import Foundation
import SwiftUI

struct ArtifactInstructions: View {
    let type: ArtifactType

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(instructionTitle)
                .font(.subheadline.bold())
            Text(instructionBody)
                .font(.footnote)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var instructionTitle: String {
        switch type {
        case .budgetJars:    return "How to use: Build Your Budget"
        case .needsWants:    return "How to use: Needs vs. Wants"
        case .goalTimeline:  return "How to use: Goal Timeline"
        case .workValue:     return "How to use: Work Value Match"
        case .healthWheel:   return "How to use: Health Impact Wheel"
        case .balanceScale:  return "How to use: Creation vs. Consumption"
        case .scrollSpend:   return "How to use: Scroll & Spend"
        case .conversationSim: return "How to use: Money Conversation Simulator"
        }
    }

    private var instructionBody: String {
        switch type {
        case .budgetJars:
            return "Tap coins to add them into Save, Spend, or Share. Try different splits that match your goals."
        case .needsWants:
            return "Toggle each item between Need and Want. Justify your choice—some items can be either."
        case .goalTimeline:
            return "Classify goals as Short or Long term. Adjust weekly savings to see simple projections."
        case .workValue:
            return "Mark tasks as Financial or Social value. Consider how each helps your future."
        case .healthWheel:
            return "Press SPIN for a scenario. Pick a money habit that would help most."
        case .balanceScale:
            return "Move sliders to balance creating vs. consuming. Notice how small shifts compound."
        case .scrollSpend:
            return "Swipe posts and choose Buy, Save for Later, or Skip. Track your budget."
        case .conversationSim:
            return "Pick the most respectful, clear, goal-aligned responses to earn points."
        }
    }
}
