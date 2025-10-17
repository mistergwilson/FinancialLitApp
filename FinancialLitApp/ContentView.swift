import SwiftUI

struct ContentView: View {
    @ObservedObject var viewModel: UnitViewModel

    @AppStorage("showTitleOnLaunch") private var showTitleOnLaunch: Bool = true
    @AppStorage("lastIndex") private var lastIndex: Int = 0
    @State private var showTitle: Bool = false

    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [Color(.systemIndigo).opacity(0.2), Color(.systemTeal).opacity(0.2)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            .overlay(
                Circle().fill(Color.blue.opacity(0.08))
                    .frame(width: 260, height: 260)
                    .blur(radius: 60)
                    .offset(x: -120, y: -320)
            )
            .overlay(
                Circle().fill(Color.purple.opacity(0.08))
                    .frame(width: 300, height: 300)
                    .blur(radius: 70)
                    .offset(x: 130, y: 360)
            )

            // Outer vertical pager (sections)
            VerticalPager(currentIndex: $viewModel.currentIndex,
                          pageCount: viewModel.sections.count) { index in
                SectionPage(
                    section: viewModel.sections[index],
                    index: index,
                    total: viewModel.sections.count,
                    score: viewModel.totalScore,        // score lives only in the top bar now
                    onAnswer: { correct in
                        if correct { viewModel.totalScore += 1 }
                    }
                )
            }
        }
        // ✅ Top bar is part of layout (never overlaps content)
        .safeAreaInset(edge: .top) {
            HStack(spacing: 8) {
                // Main Menu button
                Button {
                    showTitle = true
                } label: {
                    Image(systemName: "house.fill")
                        .font(.title3)
                        .foregroundColor(.primary)
                        .padding(10)
                        .background(.ultraThinMaterial, in: Circle())
                        .shadow(radius: 2, y: 1)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Open Main Menu")
                .keyboardShortcut("m", modifiers: [.command])

                // Section index
                Label("\(viewModel.currentIndex + 1)/\(viewModel.sections.count)",
                      systemImage: "rectangle.on.rectangle.angled")
                    .padding(.horizontal, 10).padding(.vertical, 8)
                    .background(.ultraThinMaterial, in: Capsule())

                Spacer()

                // Score — shown only here
                Label("Score: \(viewModel.totalScore)", systemImage: "star.fill")
                    .padding(.horizontal, 10).padding(.vertical, 8)
                    .background(.ultraThinMaterial, in: Capsule())
            }
            .font(.footnote)
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .onAppear { showTitle = showTitleOnLaunch }
        .onChange(of: viewModel.currentIndex) { newValue in
            lastIndex = newValue
        }
        .fullScreenCover(isPresented: $showTitle) {
            TitleScreen(viewModel: viewModel, isPresented: $showTitle)
        }
    }
}
