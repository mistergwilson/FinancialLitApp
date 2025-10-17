//
//  VocabularyView.swift
//  FinancialLitApp
//
//  Created by Admin on 9/24/25.
//

import Foundation
import SwiftUI

/// Pill-style chips that open a definition sheet when tapped.
struct VocabularyView: View {
    let items: [String]

    @State private var activeEntry: GlossaryEntry? = nil
    @State private var haptic = UIImpactFeedbackGenerator(style: .light)

    var body: some View {
        if items.isEmpty {
            Text("No key terms listed yet. Check back soon!")
                .font(.footnote.italic())
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            VStack(alignment: .leading, spacing: 8) {
                Text("Tap a term to see a quick definition.")
                    .font(.caption)
                    .foregroundColor(.secondary)

                TagWrap(spacing: 8, lineSpacing: 8) {
                    ForEach(items, id: \.self) { term in
                        Button {
                            haptic.impactOccurred()
                            if let entry = Glossary.entry(for: term) {
                                activeEntry = entry
                            } else {
                                // Fallback if a term isn't in the glossary yet
                                activeEntry = GlossaryEntry(
                                    term: term,
                                    definition: "Definition coming soon.",
                                    example: nil
                                )
                            }
                        } label: {
                            Chip(text: term)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("\(term), show definition")
                    }
                }
                .padding(.vertical, 4)
            }
            .sheet(item: $activeEntry) { entry in
                DefinitionSheetView(entry: entry)
                    .presentationDetents([.fraction(0.35), .medium, .large])
                    .presentationDragIndicator(.visible)
            }
        }
    }
}

// MARK: - Chip

private struct Chip: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.footnote.bold())
            .foregroundColor(.primary)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Capsule().fill(Color.accentColor.opacity(0.15)))
            .overlay(Capsule().stroke(Color.accentColor.opacity(0.25), lineWidth: 1))
    }
}

// MARK: - Definition Sheet

private struct DefinitionSheetView: View {
    let entry: GlossaryEntry
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Definition", systemImage: "book.fill")
                    .font(.subheadline.bold())
                    .foregroundColor(.secondary)
                Spacer()
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .foregroundColor(.primary)
                        .padding(6)
                        .background(.thinMaterial, in: Circle())
                }
                .buttonStyle(.plain)
            }

            Text(entry.term)
                .font(.title3.bold())

            Text(entry.definition)
                .font(.body)

            if let ex = entry.example, !ex.isEmpty {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "lightbulb.fill")
                        .foregroundColor(.yellow)
                    Text(ex)
                        .font(.callout)
                }
                .padding(.top, 4)
            }

            Spacer(minLength: 0)
        }
        .padding(18)
    }
}

// MARK: - TagWrap Layout (iOS 16)

struct TagWrap: Layout {
    var spacing: CGFloat = 8
    var lineSpacing: CGFloat = 8

    init(spacing: CGFloat = 8, lineSpacing: CGFloat = 8) {
        self.spacing = spacing
        self.lineSpacing = lineSpacing
    }

    func sizeThatFits(proposal: ProposedViewSize,
                      subviews: Subviews,
                      cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? UIScreen.main.bounds.width
        guard maxWidth > 0 else { return .zero }

        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0

        for sub in subviews {
            let size = sub.sizeThatFits(.unspecified)
            if x > 0, x + size.width > maxWidth {
                x = 0
                y += rowHeight + lineSpacing
                rowHeight = 0
            }
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
        }
        return CGSize(width: maxWidth, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect,
                       proposal: ProposedViewSize,
                       subviews: Subviews,
                       cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0

        for sub in subviews {
            let size = sub.sizeThatFits(.unspecified)
            if x > bounds.minX, x + size.width > bounds.maxX {
                x = bounds.minX
                y += rowHeight + lineSpacing
                rowHeight = 0
            }
            sub.place(
                at: CGPoint(x: x, y: y),
                proposal: ProposedViewSize(width: size.width, height: size.height)
            )
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
