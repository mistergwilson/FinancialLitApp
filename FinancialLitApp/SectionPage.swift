//
//  SectionPage.swift
//  FinancialLitApp
//
//  Created by Admin on 9/22/25.
//

import Foundation
import SwiftUI

/// A single "section" now contains its own vertical pager of 4 full-screen subpages:
/// 0) Video  1) Vocab+Ideas  2) Lab  3) Quiz+Cliffhanger
struct SectionPage: View {
    let section: SectionData
    let index: Int
    let total: Int
    let score: Int
    let onAnswer: (Bool) -> Void

    @State private var subIndex: Int = 0

    var body: some View {
        VerticalPager(currentIndex: $subIndex, pageCount: 4) { page in
            switch page {
            case 0:
                SectionVideoPage(
                    section: section,
                    sectionIndex: index,
                    totalSections: total,
                    score: score
                )
            case 1:
                SectionVocabIdeasPage(
                    section: section,
                    sectionIndex: index,
                    totalSections: total,
                    score: score
                )
            case 2:
                SectionLabPage(
                    section: section,
                    sectionIndex: index,
                    totalSections: total,
                    score: score
                )
            default:
                SectionQuizPage(
                    section: section,
                    sectionIndex: index,
                    totalSections: total,
                    score: score,
                    onAnswer: onAnswer
                )
            }
        }
    }
}
