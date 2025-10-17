//
//  LessonVideoPlayer.swift
//  FinancialLitApp
//
//  Created by Admin on 9/23/25.
//

import Foundation
import SwiftUI
import AVKit

/// A full-bleed video hero sized to the device height. If a video isn't available,
/// a branded placeholder is shown. Tap to play/pause; long-press to toggle mute.
struct HeroVideoView: View {
    let title: String
    let videoURLString: String?
    let bundledName: String?
    let bundledExt: String?

    @State private var player: AVPlayer?
    @State private var isPlaying = false
    @State private var isMuted = true

    var body: some View {
        ZStack {
            // Background video or placeholder
            if let p = player {
                VideoPlayer(player: p)
                    .ignoresSafeArea(edges: [])
                    .onAppear {
                        p.isMuted = isMuted
                        // Do not auto-play; let user tap to play (TikTok feel)
                    }
                    .onDisappear {
                        p.pause()
                        isPlaying = false
                    }
                    .overlay(gradientOverlay, alignment: .bottom)
            } else {
                placeholder
                    .overlay(gradientOverlay, alignment: .bottom)
            }

            // Minimal overlay controls
            VStack {
                HStack {
                    Spacer()
                    muteButton
                        .padding(.trailing, 12)
                        .padding(.top, 12)
                }
                Spacer()
                VStack(spacing: 10) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(.black.opacity(0.35), in: Capsule())
                    playPauseButton
                }
                .padding(.bottom, 24)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { togglePlay() }
        .onLongPressGesture { toggleMute() }
        .onAppear { preparePlayerIfNeeded() }
    }

    // MARK: UI Pieces

    private var gradientOverlay: some View {
        LinearGradient(colors: [Color.black.opacity(0.0), Color.black.opacity(0.65)],
                       startPoint: .center, endPoint: .bottom)
            .allowsHitTesting(false)
    }

    private var playPauseButton: some View {
        Button {
            togglePlay()
        } label: {
            Label(isPlaying ? "Pause" : "Play", systemImage: isPlaying ? "pause.circle.fill" : "play.circle.fill")
                .font(.system(size: 36, weight: .semibold))
                .foregroundColor(.white)
                .shadow(radius: 8)
        }
        .buttonStyle(.plain)
    }

    private var muteButton: some View {
        Button {
            toggleMute()
        } label: {
            Image(systemName: isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
                .padding(8)
                .background(.black.opacity(0.35), in: Circle())
        }
        .buttonStyle(.plain)
    }

    private var placeholder: some View {
        ZStack {
            LinearGradient(colors: [Color.indigo.opacity(0.25), Color.teal.opacity(0.25)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
            VStack(spacing: 8) {
                Image(systemName: "play.circle.fill")
                    .font(.system(size: 56, weight: .semibold))
                    .foregroundColor(.white)
                Text("Lesson Video")
                    .font(.headline)
                    .foregroundColor(.white)
                Text("Tap to play")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.9))
            }
        }
    }

    // MARK: Player helpers

    private func preparePlayerIfNeeded() {
        guard player == nil else { return }
        if let s = videoURLString, let url = URL(string: s) {
            player = AVPlayer(url: url)
        } else if let name = bundledName, let ext = bundledExt,
                  let url = Bundle.main.url(forResource: name, withExtension: ext) {
            player = AVPlayer(url: url)
        } else {
            player = nil
        }
    }

    private func togglePlay() {
        guard let p = player else { return }
        if isPlaying {
            p.pause()
            isPlaying = false
        } else {
            p.play()
            isPlaying = true
        }
    }

    private func toggleMute() {
        isMuted.toggle()
        player?.isMuted = isMuted
    }
}

