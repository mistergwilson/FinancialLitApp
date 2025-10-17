//
//  SpinLabHabits.swift
//  FinancialLitApp
//
//  Created by Admin on 9/26/25.
//

import Foundation
import SwiftUI

// MARK: - Model

struct MoneyHabit: Identifiable, Hashable {
    let id = UUID()
    let icon: String
    let title: String
    let detail: String

    static let defaults: [MoneyHabit] = [
        .init(icon: "calendar.badge.clock",
              title: "24-Hour Rule",
              detail: "Wait a day before buying non-essentials to reduce impulse spending."),
        .init(icon: "chart.bar.fill",
              title: "Track It",
              detail: "Log every purchase today—just the amount and what it was for."),
        .init(icon: "banknote.fill",
              title: "Pay Yourself First",
              detail: "Move a small amount to savings immediately when you get money."),
        .init(icon: "tag.fill",
              title: "Compare Prices",
              detail: "Check at least two options or stores before buying."),
        .init(icon: "gift.fill",
              title: "Give a Little",
              detail: "Share 5–10% to support others or a cause you care about."),
        .init(icon: "cart.badge.plus",
              title: "Needs First",
              detail: "Cover needs (food, transport) before wants this week."),
        .init(icon: "iphone.case.fill",
              title: "Unfollow Temptations",
              detail: "Mute 3 accounts that trigger impulse buys."),
        .init(icon: "creditcard.fill",
              title: "Cash Envelope",
              detail: "Pick one category (snacks/coffee) and set a fixed cash limit."),
        .init(icon: "checkmark.seal.fill",
              title: "Plan the Purchase",
              detail: "Write what, why, and how you’ll pay—then decide."),
        .init(icon: "arrow.triangle.2.circlepath",
              title: "Swap & Save",
              detail: "Swap one low-value habit (30 min scroll) for a skill or side project.")
    ]
}

// MARK: - Panel

struct SpinLabHabitsPanel: View {
    let habits: [MoneyHabit] = MoneyHabit.defaults
    private let maxSelect = 3

    @State private var selected = Set<UUID>()
    @State private var showSaved = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Choose money habits for this scenario")
                    .font(.subheadline.bold())
                Spacer()
                Text("\(selected.count)/\(maxSelect) selected")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(habits) { habit in
                        HabitChip(habit: habit, isOn: selected.contains(habit.id)) {
                            toggle(habit)
                        }
                    }
                }
                .padding(.vertical, 2)
            }

            if showSaved {
                HStack(spacing: 6) {
                    Image(systemName: "hand.thumbsup.fill").foregroundColor(.green)
                    Text("Nice! Habits saved for this scenario.")
                        .font(.footnote.bold())
                        .foregroundColor(.green)
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }

            HStack {
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                        selected.removeAll()
                        showSaved = false
                    }
                    haptic(.rigid)
                } label: {
                    Label("Clear", systemImage: "xmark.circle")
                        .padding(.horizontal, 12).padding(.vertical, 8)
                }
                .background(.thinMaterial, in: Capsule())

                Spacer()

                Button {
                    withAnimation(.easeInOut) { showSaved = true }
                    haptic(.light)
                } label: {
                    Label("Save Choices", systemImage: "tray.and.arrow.down.fill")
                        .padding(.horizontal, 12).padding(.vertical, 8)
                }
                .buttonStyle(.borderedProminent)
                .tint(.pink)
                .disabled(selected.isEmpty)
            }
        }
        .padding(12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(Color.secondary.opacity(0.15), lineWidth: 1)
        )
        .animation(.easeInOut(duration: 0.2), value: selected)
        .animation(.easeInOut(duration: 0.2), value: showSaved)
    }

    private func toggle(_ habit: MoneyHabit) {
        if selected.contains(habit.id) {
            selected.remove(habit.id)
        } else {
            guard selected.count < maxSelect else { return }
            selected.insert(habit.id)
        }
    }

    private func haptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: style).impactOccurred()
        #endif
    }
}

// MARK: - Chip

private struct HabitChip: View {
    let habit: MoneyHabit
    let isOn: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: habit.icon)
                    .font(.body)
                    .symbolRenderingMode(.hierarchical)
                VStack(alignment: .leading, spacing: 2) {
                    Text(habit.title).font(.footnote.bold())
                    Text(habit.detail)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(minWidth: 220, alignment: .leading)
            .background(isOn ? Color.accentColor.opacity(0.15) : Color.gray.opacity(0.06))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(isOn ? Color.accentColor.opacity(0.6) : Color.secondary.opacity(0.15), lineWidth: 1)
            )
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }
}
