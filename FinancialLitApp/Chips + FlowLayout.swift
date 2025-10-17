//
//  Chips + FlowLayout.swift
//  FinancialLitApp
//
//  Created by Admin on 9/22/25.
//

import Foundation
import SwiftUI

struct FlexibleChips: View {
    let items: [String]
    var body: some View {
        FlowLayout(spacing: 8, alignment: .leading) {
            ForEach(items, id: \.self) { item in
                Text(item)
                    .font(.footnote.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color.accentColor.opacity(0.15)))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// Simple, flexible wrap layout
struct FlowLayout<Content: View>: View {
    let spacing: CGFloat
    let alignment: HorizontalAlignment
    @ViewBuilder let content: Content

    init(spacing: CGFloat = 8,
         alignment: HorizontalAlignment = .leading,
         @ViewBuilder content: () -> Content) {
        self.spacing = spacing
        self.alignment = alignment
        self.content = content()
    }

    var body: some View {
        GeometryReader { proxy in
            self.generate(in: proxy.size)
        }
        .frame(minHeight: 10)
    }

    private func generate(in size: CGSize) -> some View {
        var width: CGFloat = 0
        var height: CGFloat = 0

        return ZStack(alignment: Alignment(horizontal: alignment, vertical: .top)) {
            content
                .alignmentGuide(.leading) { d in
                    if abs(width - d.width) > size.width {
                        width = 0
                        height -= (d.height + spacing)
                    }
                    let result = width
                    width -= (d.width + spacing)
                    return result
                }
                .alignmentGuide(.top) { _ in height }
        }
    }
}
