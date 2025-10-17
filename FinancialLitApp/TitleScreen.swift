//
//  TitleScreen.swift
//  FinancialLitApp
//
//  Created by Admin on 9/24/25.
//

import Foundation
import SwiftUI

struct TitleScreen: View {
    @ObservedObject var viewModel: UnitViewModel
    @Binding var isPresented: Bool

    @AppStorage("showTitleOnLaunch") private var showOnLaunch: Bool = true
    @AppStorage("lastIndex") private var lastIndex: Int = 0

    @State private var coinY: CGFloat = -140
    @State private var coinOpacity: Double = 0.0

    var body: some View {
        ZStack {
            // Background
            LinearGradient(colors: [Color.pink.opacity(0.25), Color.purple.opacity(0.25)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
            .ignoresSafeArea()
            .overlay(
                Circle().fill(Color.white.opacity(0.12))
                    .frame(width: 320, height: 320)
                    .blur(radius: 60)
                    .offset(x: -120, y: -300)
            )
            .overlay(
                Circle().fill(Color.white.opacity(0.10))
                    .frame(width: 380, height: 380)
                    .blur(radius: 70)
                    .offset(x: 160, y: 360)
            )

            VStack(spacing: 12) {
                Spacer(minLength: 20)

                // Pig + animated coin
                ZStack {
                    Image(systemName: "piggy.bank.fill")
                        .font(.system(size: 96, weight: .regular))
                        .foregroundColor(Color(hue: 0.94, saturation: 0.50, brightness: 0.95)) // bright pink
                        .shadow(color: .pink.opacity(0.3), radius: 12, y: 6)

                    // Falling coin animation
                    CoinBadge()
                        .frame(width: 40, height: 40)
                        .offset(y: coinY)
                        .opacity(coinOpacity)
                        .onAppear(perform: startCoinLoop)
                }
                .padding(.top, 30)

                Text("Vibe Financial Literacy")
                    .font(.title.bold())
                Text("Unit 1 — Money, Choices, and You")
                    .font(.headline)
                    .foregroundStyle(.secondary)

                // Primary actions
                HStack(spacing: 12) {
                    Button {
                        viewModel.currentIndex = 0
                        isPresented = false
                    } label: {
                        Label("Start Unit", systemImage: "play.fill")
                            .padding(.horizontal, 18).padding(.vertical, 12)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.pink)

                    if lastIndex >= 0 && lastIndex < viewModel.sections.count && lastIndex != 0 {
                        Button {
                            viewModel.currentIndex = lastIndex
                            isPresented = false
                        } label: {
                            Label("Resume: \(lastIndex + 1)", systemImage: "arrow.uturn.right.circle.fill")
                                .padding(.horizontal, 14).padding(.vertical, 12)
                        }
                        .buttonStyle(.bordered)
                    }
                }
                .padding(.top, 6)

                // Section picker (jump anywhere)
                GroupBox {
                    ScrollView {
                        LazyVStack(spacing: 10) {
                            ForEach(Array(viewModel.sections.enumerated()), id: \.offset) { (idx, sec) in
                                Button {
                                    viewModel.currentIndex = idx
                                    isPresented = false
                                } label: {
                                    HStack(spacing: 12) {
                                        Text(String(format: "#%02d", idx + 1))
                                            .font(.subheadline.monospacedDigit().bold())
                                            .padding(8)
                                            .background(Capsule().fill(Color.pink.opacity(0.15)))
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(sec.title).font(.subheadline.bold())
                                            Text("\(sec.vocab.count) vocab • \(sec.quiz.count) quiz qs")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    .padding(12)
                                    .background(
                                        RoundedRectangle(cornerRadius: 14)
                                            .fill(.ultraThinMaterial)
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 6)
                    }
                    .frame(maxHeight: 260)
                } label: {
                    Label("Jump to a Section", systemImage: "list.bullet.rectangle.portrait")
                        .font(.subheadline.bold())
                }
                .padding(.horizontal)

                // Toggle to show on launch
                Toggle(isOn: $showOnLaunch) {
                    Text("Show this screen on launch")
                        .font(.footnote)
                }
                .toggleStyle(SwitchToggleStyle(tint: .pink))
                .padding(.top, 4)
                .padding(.horizontal)

                // Close
                Button {
                    isPresented = false
                } label: {
                    Label("Continue", systemImage: "arrow.up.right.circle.fill")
                        .padding(.horizontal, 16).padding(.vertical, 10)
                }
                .buttonStyle(.bordered)
                .padding(.bottom, 10)

                Spacer(minLength: 10)
            }
            .padding(.horizontal)
        }
    }

    // MARK: - Coin animation loop
    private func startCoinLoop() {
        coinY = -140
        coinOpacity = 0
        withAnimation(.easeOut(duration: 0.15)) { coinOpacity = 1 }
        withAnimation(.interpolatingSpring(stiffness: 280, damping: 16)) { coinY = 18 }
        // bounce
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            withAnimation(.interpolatingSpring(stiffness: 400, damping: 18)) { coinY = 4 }
        }
        // fade and restart
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            withAnimation(.easeInOut(duration: 0.25)) { coinOpacity = 0 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                startCoinLoop()
            }
        }
    }
}

// Simple coin badge (vector, no assets)
private struct CoinBadge: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(LinearGradient(colors: [Color.yellow, Color.orange],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
            Circle()
                .stroke(Color.orange.opacity(0.6), lineWidth: 2)
            Circle()
                .inset(by: 6)
                .stroke(Color.white.opacity(0.6), lineWidth: 2)
            Image(systemName: "dollarsign")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.white.opacity(0.9))
        }
        .shadow(color: .black.opacity(0.15), radius: 3, y: 2)
    }
}
