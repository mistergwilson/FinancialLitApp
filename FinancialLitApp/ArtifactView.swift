import SwiftUI

struct ArtifactView: View {
    let type: ArtifactType

    var body: some View {
        switch type {
        case .budgetJars:      BudgetJarsView()
        case .needsWants:      NeedsWantsView()
        case .goalTimeline:    GoalTimelineView()
        case .workValue:       WorkValueMatchView()
        case .healthWheel:     HealthImpactWheelView()
        case .balanceScale:    BalanceScaleView()
        case .scrollSpend:     ScrollSpendView()
        case .conversationSim: ConversationSimView()
        }
    }
}

// 1) Build Your Budget
struct BudgetJarsView: View {
    @State private var save = 0
    @State private var spend = 0
    @State private var share = 0
    @State private var coins = 12
    var body: some View {
        VStack(spacing: 10) {
            Text("Coins left: \(coins)")
                .font(.footnote)
                .foregroundStyle(.secondary)
            HStack(spacing: 12) {
                Jar(title: "Save", amount: save, color: .green) { add(.save) }
                Jar(title: "Spend", amount: spend, color: .blue) { add(.spend) }
                Jar(title: "Share", amount: share, color: .orange) { add(.share) }
            }
            Button(role: .destructive) {
                withAnimation { save = 0; spend = 0; share = 0; coins = 12 }
            } label: { Label("Reset", systemImage: "arrow.counterclockwise") }
        }
    }
    enum JarType { case save, spend, share }
    private func add(_ t: JarType) {
        guard coins > 0 else { return }
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
            coins -= 1
            switch t { case .save: save += 1; case .spend: spend += 1; case .share: share += 1 }
        }
    }
    struct Jar: View {
        let title: String; let amount: Int; let color: Color; let onTap: () -> Void
        var body: some View {
            Button(action: onTap) {
                VStack {
                    ZStack(alignment: .bottom) {
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(color.opacity(0.6), lineWidth: 2)
                            .frame(width: 90, height: 110)
                            .background(RoundedRectangle(cornerRadius: 12).fill(color.opacity(0.12)))
                        Text("\(amount)").font(.title3.bold()).padding(.bottom, 6)
                    }
                    Text(title).font(.footnote)
                }
            }.buttonStyle(.plain)
        }
    }
}

// MARK: - Model

private enum NWCategory: String, CaseIterable, Identifiable {
    case need = "Need"
    case want = "Want"
    var id: String { rawValue }
}

private struct NWItem: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let correct: NWCategory
}

// MARK: - View

struct NeedsWantsView: View {
    // 10 items (5 needs, 5 wants)
    @State private var items: [NWItem] = [
        .init(title: "Groceries at home",           correct: .need),
        .init(title: "Internet for schoolwork",     correct: .need),
        .init(title: "Warm winter coat",            correct: .need),
        .init(title: "Bus pass to school/work",     correct: .need),
        .init(title: "Toothpaste & soap",           correct: .need),
        .init(title: "Latest phone case",           correct: .want),
        .init(title: "Premium streaming upgrade",   correct: .want),
        .init(title: "Limited-edition sneakers",    correct: .want),
        .init(title: "Game currency / skins",       correct: .want),
        .init(title: "Concert merch",               correct: .want),
    ].shuffled()

    @State private var selections: [UUID: NWCategory] = [:]
    @State private var showResult = false

    private var selectedNeedCount: Int {
        selections.values.filter { $0 == .need }.count
    }
    private var selectedWantCount: Int {
        selections.values.filter { $0 == .want }.count
    }
    private var allAnswered: Bool {
        selections.keys.count == items.count
    }
    private var score: Int {
        items.reduce(0) { partial, item in
            partial + ((selections[item.id] == item.correct) ? 1 : 0)
        }
    }

    var body: some View {
        GeometryReader { proxy in
            let columns = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]

            VStack(spacing: 12) {
                // Top meta row
                HStack {
                    Label("Items: \(items.count)", systemImage: "list.bullet.rectangle")
                    Spacer()
                    Label("Need: \(selectedNeedCount)", systemImage: "square.and.pencil")
                    Label("Want: \(selectedWantCount)", systemImage: "sparkles")
                }
                .font(.footnote.bold())
                .foregroundStyle(.secondary)

                // Cards grid
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 10) {
                        ForEach(items) { item in
                            Card(item: item,
                                 selection: selections[item.id],
                                 showResult: showResult) { newCat in
                                selections[item.id] = newCat
                            }
                        }
                    }
                    .padding(.top, 4)
                }

                // Actions
                HStack {
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                            items.shuffle()
                            selections.removeAll()
                            showResult = false
                        }
                    } label: {
                        Label("Reset", systemImage: "arrow.counterclockwise")
                            .padding(.horizontal, 12).padding(.vertical, 8)
                    }
                    .background(.thinMaterial, in: Capsule())

                    Spacer()

                    Button {
                        withAnimation(.easeInOut) { showResult = true }
                        // Optional haptic
                        #if canImport(UIKit)
                        let gen = UINotificationFeedbackGenerator()
                        gen.notificationOccurred(.success)
                        #endif
                    } label: {
                        Label("Check Answers", systemImage: "checkmark.seal.fill")
                            .padding(.horizontal, 12).padding(.vertical, 8)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.green)
                    .disabled(!allAnswered)
                }

                // Score feedback (local to this activity)
                if showResult {
                    HStack(spacing: 8) {
                        Image(systemName: "star.circle.fill")
                        Text("You got \(score) / \(items.count) correct.")
                            .font(.subheadline.bold())
                    }
                    .foregroundColor(.green)
                    .padding(.top, 4)
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }
            .padding(12)
        }
    }
}

// MARK: - Card

private struct Card: View {
    let item: NWItem
    let selection: NWCategory?
    let showResult: Bool
    let onSelect: (NWCategory) -> Void

    var isCorrect: Bool {
      guard let selection else { return false }
      return selection == item.correct
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(item.title)
                .font(.subheadline.bold())
                .fixedSize(horizontal: false, vertical: true)
                .multilineTextAlignment(.leading)

            Picker("Choose", selection: Binding(
                get: { selection ?? NWCategory.need }, // default visual position; we’ll tint to indicate not chosen
                set: { onSelect($0) }
            )) {
                ForEach(NWCategory.allCases) { cat in
                    Text(cat.rawValue).tag(cat)
                }
            }
            .pickerStyle(.segmented)
            .padding(.bottom, 2)
        }
        .padding(12)
        .background(background)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(borderColor, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .animation(.easeInOut(duration: 0.2), value: showResult)
    }

    private var background: some View {
        let base = Color.gray.opacity(0.06)
        if showResult {
            return (isCorrect ? Color.green.opacity(0.18) : Color.red.opacity(0.18))
        } else if selection == nil {
            return base
        } else {
            return Color.accentColor.opacity(0.10)
        }
    }

    private var borderColor: Color {
        if showResult {
            return isCorrect ? .green.opacity(0.55) : .red.opacity(0.55)
        } else {
            return Color.secondary.opacity(0.15)
        }
    }
}


// 3) Goal Timeline
struct GoalTimelineView: View {
    struct Goal: Identifiable { let id = UUID(); let name: String; var isShort: Bool }
    @State private var goals: [Goal] = [
        .init(name: "Concert ticket ($120)", isShort: true),
        .init(name: "Laptop ($900)", isShort: false),
        .init(name: "Buy a used car ($2000)", isShort: false),
        .init(name: "New outfit for party ($80)", isShort: true),
        .init(name: "Emergency fund starter ($500)", isShort: true)
    ]
    @State private var savePerWeek: Double = 10
    var body: some View {
        VStack(spacing: 10) {
            ForEach($goals) { $g in
                HStack {
                    Text(g.name)
                    Spacer()
                    Picker("", selection: $g.isShort) {
                        Text("Short").tag(true)
                        Text("Long").tag(false)
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 140)
                }
            }
            VStack(alignment: .leading) {
                Text("Save per week: $\(Int(savePerWeek))")
                Slider(value: $savePerWeek, in: 5...50, step: 5)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text("Projection (12 weeks): $\(Int(savePerWeek * 12))")
                ProgressView(value: savePerWeek / 50)
            }
        }
    }
}

// 4) Work Value Match
struct WorkValueMatchView: View {
    struct Task: Identifiable { let id = UUID(); let name: String; var financial = false; var social = false }
    @State private var tasks: [Task] = [
        .init(name: "Babysitting"),
        .init(name: "Volunteering at food bank"),
        .init(name: "Tutoring younger student"),
        .init(name: "Fast-food shift")
    ]
    var body: some View {
        VStack(spacing: 10) {
            ForEach($tasks) { $t in
                HStack {
                    Text(t.name)
                    Spacer()
                    Toggle("Financial", isOn: $t.financial).labelsHidden().tint(.blue)
                    Toggle("Social", isOn: $t.social).labelsHidden().tint(.orange)
                }
            }
            HStack {
                Label("Financial: \(tasks.filter{ $0.financial }.count)", systemImage: "dollarsign.circle")
                Spacer()
                Label("Social: \(tasks.filter{ $0.social }.count)", systemImage: "person.2.circle")
            }
            .font(.footnote)
            .foregroundStyle(.secondary)
        }
    }
}

// 5) Health Impact Wheel
struct HealthImpactWheelView: View {
    let scenarios = [
        "Sprained ankle — fewer work hours this week.",
        "Great sleep — better focus at school + job.",
        "Family support — splits costs for rides.",
        "Stress spike — impulse spend on delivery."
    ]
    @State private var result: String = "Tap SPIN to get a scenario."
    @State private var spinning = false
    var body: some View {
        VStack(spacing: 10) {
            Text(result).font(.subheadline).multilineTextAlignment(.center)
            Button {
                withAnimation(.easeInOut(duration: 0.4)) { spinning = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                    result = scenarios.randomElement()!
                    withAnimation(.spring()) { spinning = false }
                }
            } label: {
                Label("SPIN", systemImage: "arrow.2.circlepath.circle.fill").font(.headline)
            }
            .buttonStyle(.borderedProminent)
            .tint(.red)
            .rotationEffect(.degrees(spinning ? 360 : 0))
        }
    }
}

// 6) Balance Scale
struct BalanceScaleView: View {
    @State private var creation: Double = 3
    @State private var consumption: Double = 10
    var ratio: Double { max(0.0, creation / max(1, consumption)) }
    var body: some View {
        VStack(spacing: 10) {
            SliderRow(title: "Creation (hrs/wk)", value: $creation, range: 0...20)
            SliderRow(title: "Consumption (hrs/wk)", value: $consumption, range: 0...30)
            VStack(alignment: .leading, spacing: 6) {
                Text("Creation/Consumption Ratio: \(String(format: "%.2f", ratio))")
                ProgressView(value: min(ratio/1.0, 1.0))
            }
        }
    }
    struct SliderRow: View {
        let title: String; @Binding var value: Double; let range: ClosedRange<Double>
        var body: some View {
            VStack(alignment: .leading) {
                Text("\(title): \(Int(value))")
                Slider(value: $value, in: range, step: 1)
            }
        }
    }
}

// 7) Scroll & Spend
struct ScrollSpendView: View {
    struct Post: Identifiable { let id = UUID(); let title: String; let cost: Int; let sponsored: Bool }
    @State private var posts: [Post] = [
        .init(title: "Trending Hoodie", cost: 45, sponsored: true),
        .init(title: "Concert Tickets", cost: 75, sponsored: false),
        .init(title: "Creator Headphones", cost: 95, sponsored: true)
    ]
    @State private var budget: Int = 120
    @State private var saved: Int = 0
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Label("Budget: $\(budget)", systemImage: "wallet.pass.fill")
                Spacer()
                Label("Saved Later: \(saved)", systemImage: "bookmark.fill")
            }
            .font(.footnote)
            .foregroundStyle(.secondary)
            ForEach(posts) { p in
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(p.title).font(.subheadline.bold())
                        if p.sponsored {
                            Text("Sponsored")
                                .font(.caption2)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Capsule().fill(Color.yellow.opacity(0.25)))
                        }
                        Spacer()
                        Text("$\(p.cost)").font(.callout.bold())
                    }
                    HStack {
                        Button { if budget >= p.cost { budget -= p.cost } } label: {
                            Label("Buy", systemImage: "cart.fill")
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.green)

                        Button { saved += 1 } label: {
                            Label("Save", systemImage: "bookmark")
                        }
                        .buttonStyle(.bordered)

                        Button {} label: { Label("Skip", systemImage: "hand.thumbsdown") }
                        .buttonStyle(.bordered)
                        .tint(.gray)
                    }
                }
                .padding(10)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color.gray.opacity(0.08)))
            }
        }
    }
}

// 8) Conversation Simulator
struct ConversationSimView: View {
    struct Scenario: Identifiable { let id = UUID(); let prompt: String; let options: [String]; let best: Int }
    @State private var cases: [Scenario] = [
        .init(prompt: "Friend wants an expensive restaurant outside your budget.",
              options: ["Agree anyway to avoid awkwardness.",
                        "Suggest a lower-cost option and explain your saving goal.",
                        "Cancel and ignore messages."], best: 1),
        .init(prompt: "Group project—how to split costs?",
              options: ["Offer to pay all to ‘get it done’.",
                        "Set a budget, compare options, and split evenly.",
                        "Hope someone else pays."], best: 1)
    ]
    @State private var feedback: [UUID: Bool] = [:]
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(cases) { sc in
                VStack(alignment: .leading, spacing: 8) {
                    Text(sc.prompt).font(.subheadline.bold())
                    ForEach(sc.options.indices, id: \.self) { i in
                        Button {
                            withAnimation { feedback[sc.id] = (i == sc.best) }
                            #if canImport(UIKit)
                            let gen = UINotificationFeedbackGenerator()
                            gen.notificationOccurred((i == sc.best) ? .success : .error)
                            #endif
                        } label: {
                            HStack { Image(systemName: "bubble.left.and.bubble.right"); Text(sc.options[i]); Spacer() }
                                .padding(10)
                        }
                        .background(RoundedRectangle(cornerRadius: 10).fill(Color.gray.opacity(0.06)))
                    }
                    if let ok = feedback[sc.id] {
                        Label(ok ? "Thoughtful, respectful, clear." : "Consider a more respectful, goal-aligned reply.",
                              systemImage: ok ? "checkmark.seal.fill" : "xmark.octagon.fill")
                        .foregroundColor(ok ? .green : .red)
                        .font(.footnote.bold())
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                }
                .padding(10)
                .background(RoundedRectangle(cornerRadius: 12).strokeBorder(Color.secondary.opacity(0.15)))
            }
        }
    }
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
                VStack(spacing: 16) {
                    Text("Spin for a scenario").font(.footnote).foregroundStyle(.secondary)
                    HealthImpactWheelView()
                        .padding()
                        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
                        .padding(.horizontal)
                    Spacer()
                }
                .padding(.top, 40)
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

    struct ConversationSimLabFullScreen: View {
        var body: some View {
            ZStack {
                LinearGradient(colors: [Color.gray.opacity(0.12), Color.blue.opacity(0.12)],
                               startPoint: .topLeading, endPoint: .bottomTrailing).ignoresSafeArea()
                VStack(spacing: 16) {
                    Text("Choose the most respectful reply").font(.footnote).foregroundStyle(.secondary)
                    ConversationSimView()
                        .padding()
                        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
                        .padding(.horizontal)
                    Spacer()
                }
                .padding(.top, 40)
            }
        }
    }

}
