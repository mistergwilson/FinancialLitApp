//
//  QuizView.swift
//  FinancialLitApp
//
//  Created by Admin on 9/22/25.
//

import Foundation
import SwiftUI

struct QuizView: View {
    let questions: [QuizQuestion]
    let onAnswer: (Bool) -> Void

    @State private var selections: [UUID: Int] = [:]
    @State private var feedback: [UUID: Bool] = [:]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(questions) { q in
                VStack(alignment: .leading, spacing: 8) {
                    Text(q.question)
                        .font(.subheadline.bold())

                    ForEach(q.options.indices, id: \.self) { idx in
                        Button {
                            let correct = (idx == q.correctIndex)
                            withAnimation { selections[q.id] = idx; feedback[q.id] = correct }
                            onAnswer(correct)
                            #if canImport(UIKit)
                            let gen = UINotificationFeedbackGenerator()
                            gen.notificationOccurred(correct ? .success : .error)
                            #endif
                        } label: {
                            HStack {
                                Image(systemName: selections[q.id] == idx ? "circle.inset.filled" : "circle")
                                Text(q.options[idx]).lineLimit(2)
                                Spacer()
                            }
                            .padding(10)
                        }
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(self.backgroundColor(for: q, optionIndex: idx))
                        )
                    }

                    if let fb = feedback[q.id] {
                        HStack(spacing: 6) {
                            Image(systemName: fb ? "checkmark.seal.fill" : "xmark.octagon.fill")
                                .foregroundColor(fb ? .green : .red)
                            Text(fb ? "Correct!" : "Try again")
                                .font(.footnote.bold())
                                .foregroundColor(fb ? .green : .red)
                        }
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(Color.secondary.opacity(0.15), lineWidth: 1)
                )
            }
        }
    }

    private func backgroundColor(for q: QuizQuestion, optionIndex idx: Int) -> Color {
        guard let selected = selections[q.id] else { return Color.gray.opacity(0.06) }
        if selected == idx {
            let correct = (idx == q.correctIndex)
            return correct ? Color.green.opacity(0.18) : Color.red.opacity(0.18)
        } else {
            return Color.gray.opacity(0.06)
        }
    }
}
