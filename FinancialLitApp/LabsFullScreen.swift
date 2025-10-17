import SwiftUI

// MARK: - Full-screen router with safeAreaInsets (title + instructions never cover the lab)

struct FullScreenLabContainer: View {
    let title: String
    let artifactType: ArtifactType
    var showInstructionsByDefault: Bool = true

    @State private var showInstructions: Bool = true
    @State private var scenarioCoins: Int = 12  // used by Budget lab + scenario card

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color.indigo.opacity(0.25), Color.purple.opacity(0.25)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            // Route to each full-screen lab
            Group {
                switch artifactType {
                case .budgetJars:
                    // Pass scenario coin amount to the lab; .id forces a reset when scenario changes
                    BudgetJarsLabFullScreen(initialCoins: scenarioCoins)
                        .id(scenarioCoins)
                case .needsWants:
                    NeedsWantsLabFullScreen()
                case .goalTimeline:
                    GoalTimelineLabFullScreen()
                case .workValue:
                    WorkValueLabFullScreen()
                case .healthWheel:
                    HealthWheelLabFullScreen()
                case .balanceScale:
                    BalanceScaleLabFullScreen()
                case .scrollSpend:
                    ScrollSpendLabFullScreen()
                case .conversationSim:
                    ConversationSimLabFullScreen()
                }
            }
        }
        // Top bar sits in the safe area (does not cover content)
        .safeAreaInset(edge: .top) {
            HStack {
                Text(title)
                    .font(.headline)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(.ultraThinMaterial, in: Capsule())
                Spacer()
                Button {
                    withAnimation(.easeInOut) { showInstructions.toggle() }
                } label: {
                    Label(showInstructions ? "Hide" : "How to use", systemImage: "info.circle")
                        .padding(8)
                        .background(.ultraThinMaterial, in: Capsule())
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 14)
            .padding(.top, 8)
        }
        // Bottom instructions + SCENARIO (Budget only) live in the safe area inset
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 10) {
                if showInstructions {
                    VStack(spacing: 10) {
                        ArtifactInstructions(type: artifactType)
                            .font(.footnote)
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))

                        // Scenario block for Budget lab
                        if artifactType == .budgetJars {
                            BudgetScenarioCard(coins: scenarioCoins)
                        }
                    }
                    .padding(.horizontal, 14)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }

                HStack(spacing: 6) {
                    Image(systemName: "hand.draw.fill")
                    Text("Interact with the lab")
                        .font(.caption.bold())
                }
                .padding(8)
                .background(.ultraThinMaterial, in: Capsule())
                .padding(.bottom, 8)
            }
        }
        .onAppear {
            showInstructions = showInstructionsByDefault
            if artifactType == .budgetJars {
                scenarioCoins = [8, 10, 12, 15, 18, 20].randomElement()!
            }
        }
    }
}

// MARK: - Scenario card for Budget lab

private struct BudgetScenarioCard: View {
    let coins: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Scenario", systemImage: "text.badge.plus")
                .font(.subheadline.bold())

            Text("You earned **\(coins)** coins this week. Decide how to divide them among **Save**, **Spend**, and **Share**.")
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 6) {
                Image(systemName: "info.circle")
                Text("The tray shows exactly \(coins) coins to match this scenario.")
            }
            .font(.caption)
            .foregroundColor(.secondary)
        }
        .padding(12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - Budget Lab: compact, responsive layout with DRAG-AND-DROP coins

struct BudgetJarsLabFullScreen: View {
    let initialCoins: Int

    // State initialized from initialCoins (resets when .id changes upstream)
    @State private var save = 0
    @State private var spend = 0
    @State private var share = 0
    @State private var coinsLeft: Int

    init(initialCoins: Int) {
        self.initialCoins = initialCoins
        _coinsLeft = State(initialValue: initialCoins)
    }

    var body: some View {
        GeometryReader { proxy in
            let W = proxy.size.width
            let H = proxy.size.height

            // Responsive jar sizing so all three + tray fit on-screen
            // Keeps layout comfy even on iPhone SE-style heights.
            let jarHeight = max(150, min(200, H * 0.30))
            let jarWidth  = max(80,  min(110, W * 0.26))
            let trayHeight: CGFloat = 90

            ZStack {
                // Subtle background blobs
                Circle().fill(Color.blue.opacity(0.10))
                    .frame(width: W * 0.75)
                    .blur(radius: 60)
                    .offset(x: -W * 0.25, y: -H * 0.32)
                Circle().fill(Color.purple.opacity(0.10))
                    .frame(width: W * 0.85)
                    .blur(radius: 70)
                    .offset(x: W * 0.28, y: H * 0.34)

                VStack(spacing: 8) {
                    // Header counts (compact)
                    HStack {
                        Label("Coins: \(coinsLeft)", systemImage: "bitcoinsign.circle")
                        Spacer()
                        Label("Save: \(save)", systemImage: "banknote")
                        Label("Spend: \(spend)", systemImage: "cart.fill")
                        Label("Share: \(share)", systemImage: "gift.fill")
                    }
                    .font(.footnote.bold())
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 12)

                    // Jars row (center)
                    HStack(spacing: 12) {
                        JarCompactView(title: "Save", amount: save, maxCoins: initialCoins, color: .green,
                                       width: jarWidth, height: jarHeight,
                                       onTap: { dropCoin(.save) },
                                       onDrop: { dropCoin(.save, viaDrop: true) })
                        JarCompactView(title: "Spend", amount: spend, maxCoins: initialCoins, color: .blue,
                                       width: jarWidth, height: jarHeight,
                                       onTap: { dropCoin(.spend) },
                                       onDrop: { dropCoin(.spend, viaDrop: true) })
                        JarCompactView(title: "Share", amount: share, maxCoins: initialCoins, color: .orange,
                                       width: jarWidth, height: jarHeight,
                                       onTap: { dropCoin(.share) },
                                       onDrop: { dropCoin(.share, viaDrop: true) })
                    }
                    .padding(.horizontal, 10)
                    .frame(height: jarHeight + 16)

                    // Coin tray (compact + horizontal scroll if many coins)
                    CoinTrayCompact(coinCount: coinsLeft)
                        .frame(height: trayHeight)
                        .padding(.horizontal, 10)

                    // Reset
                    Button(role: .destructive) {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                            save = 0; spend = 0; share = 0; coinsLeft = initialCoins
                        }
                        haptic(.rigid)
                    } label: {
                        Label("Reset", systemImage: "arrow.counterclockwise")
                            .padding(.horizontal, 14).padding(.vertical, 8)
                    }
                    .background(.thinMaterial, in: Capsule())
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                .padding(.top, 4)
                .padding(.bottom, 6)
            }
        }
    }

    private enum Target { case save, spend, share }

    private func dropCoin(_ target: Target, viaDrop: Bool = false) {
        guard coinsLeft > 0 else { return }
        withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
            coinsLeft -= 1
            switch target {
            case .save:  save  += 1
            case .spend: spend += 1
            case .share: share += 1
            }
        }
        haptic(.light)
    }

    private func haptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: style).impactOccurred()
        #endif
    }
}

// MARK: - Compact Jar with dropDestination + tap support

private struct JarCompactView: View {
    let title: String
    let amount: Int
    let maxCoins: Int
    let color: Color
    let width: CGFloat
    let height: CGFloat
    let onTap: () -> Void
    let onDrop: () -> Void

    @State private var dropToken = 0
    @State private var isTargeted = false

    var body: some View {
        Button {
            onTap()
            withAnimation(.spring(response: 0.45, dampingFraction: 0.75)) {
                dropToken += 1
            }
        } label: {
            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 16)
                    .fill(color.opacity(0.10))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(isTargeted ? color : color.opacity(0.55), lineWidth: isTargeted ? 3 : 2)
                            .animation(.easeInOut(duration: 0.15), value: isTargeted)
                    )
                    .frame(width: width, height: height)

                let pct = max(0.0, min(1.0, Double(amount) / Double(maxCoins)))
                RoundedRectangle(cornerRadius: 12)
                    .fill(LinearGradient(colors: [color.opacity(0.35), color.opacity(0.18)],
                                         startPoint: .top, endPoint: .bottom))
                    .frame(width: width - 12, height: (height - 24) * pct)
                    .padding(.bottom, 8)

                VStack(spacing: 2) {
                    Text(title).font(.caption.bold()).foregroundColor(.primary)
                        .lineLimit(1)
                    Text("\(amount)").font(.headline.bold()).foregroundColor(color)
                }
                .padding(.bottom, 6)

                // Small coin drop animation
                CoinDropOverlaySmall(trigger: dropToken)
                    .frame(width: width - 18, height: height - 38)
                    .padding(.bottom, 16)
            }
        }
        .buttonStyle(.plain)
        .dropDestination(for: String.self) { items, _ in
            let hasCoin = items.contains(where: { $0 == "coin" })
            guard hasCoin else { return false }
            onDrop()
            withAnimation(.spring(response: 0.45, dampingFraction: 0.75)) {
                dropToken += 1
            }
            return true
        } isTargeted: { hovering in
            isTargeted = hovering
        }
    }
}

// Smaller coin drop overlay for compact jars
private struct CoinDropOverlaySmall: View {
    let trigger: Int
    @State private var y: CGFloat = -100
    @State private var opacity: Double = 0.0

    var body: some View {
        ZStack {
            CoinView()
                .frame(width: 22, height: 22)
                .shadow(radius: 1.5, y: 1)
                .opacity(opacity)
                .offset(y: y)
        }
        .onChange(of: trigger) { _ in
            y = -100; opacity = 0
            withAnimation(.easeOut(duration: 0.12)) { opacity = 1 }
            withAnimation(.interpolatingSpring(stiffness: 300, damping: 18)) { y = 45 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
                withAnimation(.interpolatingSpring(stiffness: 420, damping: 20)) { y = 36 }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                withAnimation(.easeInOut(duration: 0.22)) { opacity = 0 }
            }
        }
    }
}

// MARK: - Compact coin tray (draggable coins; scrolls if needed)

private struct CoinTrayCompact: View {
    let coinCount: Int
    @State private var shimmer = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16)
                .fill(LinearGradient(colors: [Color.yellow.opacity(0.15), Color.orange.opacity(0.15)],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(Color.yellow.opacity(0.35), lineWidth: 1)
                )

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(0..<coinCount, id: \.self) { _ in
                        CoinView()
                            .frame(width: 26, height: 26)
                            .shadow(radius: 1, y: 0.8)
                            .draggable("coin")
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
            }
            .foregroundColor(.yellow)
            .opacity(shimmer ? 1 : 0.6)
            .onAppear {
                withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                    shimmer = true
                }
            }
        }
    }
}

// Vector coin (no asset files needed)
private struct CoinView: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(LinearGradient(colors: [Color.yellow, Color.orange],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
            Circle()
                .stroke(Color.orange.opacity(0.6), lineWidth: 2)
            Circle()
                .inset(by: 5)
                .stroke(Color.white.opacity(0.6), lineWidth: 1.8)
            Image(systemName: "dollarsign")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.white.opacity(0.9))
        }
    }
}

// MARK: - Other labs (unchanged)

struct NeedsWantsLabFullScreen: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color.green.opacity(0.12), Color.orange.opacity(0.12)],
                           startPoint: .topLeading, endPoint: .bottomTrailing).ignoresSafeArea()
            VStack(spacing: 16) {
                Text("Toggle each item: Need or Want").font(.footnote).foregroundStyle(.secondary)
                NeedsWantsView()
                    .padding()
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal)
                Spacer()
            }
            .padding(.top, 40)
        }
    }
}

struct GoalTimelineLabFullScreen: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color.purple.opacity(0.12), Color.indigo.opacity(0.12)],
                           startPoint: .topLeading, endPoint: .bottomTrailing).ignoresSafeArea()
            VStack(spacing: 16) {
                Text("Classify goals & adjust savings").font(.footnote).foregroundStyle(.secondary)
                GoalTimelineView()
                    .padding()
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal)
                Spacer()
            }
            .padding(.top, 40)
        }
    }
}

struct WorkValueLabFullScreen: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color.blue.opacity(0.12), Color.orange.opacity(0.12)],
                           startPoint: .topLeading, endPoint: .bottomTrailing).ignoresSafeArea()
            VStack(spacing: 16) {
                Text("Mark Financial vs Social value").font(.footnote).foregroundStyle(.secondary)
                WorkValueMatchView()
                    .padding()
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal)
                Spacer()
            }
            .padding(.top, 40)
        }
    }
}

struct HealthWheelLabFullScreen: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color.red.opacity(0.12), Color.pink.opacity(0.12)],
                           startPoint: .topLeading, endPoint: .bottomTrailing).ignoresSafeArea()
            // Use a scroll in case smaller devices need more room
            ScrollView {
                VStack(spacing: 16) {
                    Text("Spin for a scenario")
                        .font(.footnote)
                        .foregroundStyle(.secondary)

                    // Your existing spinner UI (unchanged)
                    HealthImpactWheelView()
                        .padding()
                        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
                        .padding(.horizontal)

                    // NEW: money habits panel (additive only)
                    SpinLabHabitsPanel()
                        .padding(.horizontal)

                    Spacer(minLength: 12)
                }
                .padding(.top, 40)
                .padding(.bottom, 12)
            }
        }
    }
}


struct BalanceScaleLabFullScreen: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color.indigo.opacity(0.12), Color.cyan.opacity(0.12)],
                           startPoint: .topLeading, endPoint: .bottomTrailing).ignoresSafeArea()
            VStack(spacing: 16) {
                Text("Adjust creation vs consumption").font(.footnote).foregroundStyle(.secondary)
                BalanceScaleView()
                    .padding()
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal)
                Spacer()
            }
            .padding(.top, 40)
        }
    }
}

struct ScrollSpendLabFullScreen: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color.pink.opacity(0.12), Color.orange.opacity(0.12)],
                           startPoint: .topLeading, endPoint: .bottomTrailing).ignoresSafeArea()
            VStack(spacing: 16) {
                Text("Decide: Buy, Save, or Skip").font(.footnote).foregroundStyle(.secondary)
                ScrollSpendView()
                    .padding()
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal)
                Spacer()
            }
            .padding(.top, 40)
        }
    }
}

// MARK: - Money Talk (Role-Play) — now scrollable
struct ConversationSimLabFullScreen: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color.gray.opacity(0.12), Color.blue.opacity(0.12)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            // Make the whole role-play card scroll vertically
            ScrollView(.vertical, showsIndicators: true) {
                VStack(spacing: 16) {
                    Text("Choose the most respectful reply")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(.top, 40)

                    // Your existing role-play view (unchanged)
                    ConversationSimView()
                        .padding()
                        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
                        .padding(.horizontal)
                        // Help long lines wrap inside the card
                        .environment(\.multilineTextAlignment, .leading)

                    Spacer(minLength: 12)
                }
                .padding(.bottom, 16) // room above bottom safe-area insets/overlays
            }
        }
    }
}

