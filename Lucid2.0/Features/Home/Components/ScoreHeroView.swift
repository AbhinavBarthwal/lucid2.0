//
//  ScoreHeroView.swift
//  Lucid2.0
//
//  Created by Antigravity on 20/09/26.
//

import SwiftUI

public struct ScoreHeroView: View {
    @State private var floating = false
    private let characterImage = "Luc"

    public init() {}

    public var body: some View {
        VStack(spacing: 0) {
            ZStack {
                // Warm glow behind Luc
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Palette.blobGlow.opacity(0.42), Palette.blobGlow.opacity(0)],
                            center: .center,
                            startRadius: 6,
                            endRadius: 165
                        )
                    )
                    .frame(width: 330, height: 330)
                    .scaleEffect(floating ? 1.06 : 0.94)

                Image(characterImage)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 200, height: 200)
                    .shadow(color: Palette.blobGlow.opacity(0.45), radius: 22, y: 10)
                    .offset(y: floating ? -6 : 6)
                    .rotationEffect(.degrees(floating ? 2.5 : -2.5))
            }
            .frame(width: 200, height: 200)
            .padding(.top, 125)
            .animation(.easeInOut(duration: 3.2).repeatForever(autoreverses: true), value: floating)
            .onAppear { floating = true }

            VStack(spacing: 4) {
                Text("Analyzing Your Score...")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(Color.white.opacity(0.6))
                Text("56 minutes left")
                    .font(.system(size: 15))
                    .foregroundStyle(Color.white.opacity(0.36))
            }
            .padding(.top, 27)

            ConnectorShape()
                .stroke(Color.white.opacity(0.2),
                        style: StrokeStyle(lineWidth: 1.6, lineCap: .round, lineJoin: .round))
                .frame(width: 212, height: 18)
                .padding(.top, 12)

            HStack(spacing: 32) {
                ScoreChip(icon: "dumbbell.fill", title: "Exercise")
                ScoreChip(icon: "list.clipboard", title: "Tests")
                ScoreChip(icon: "tree.fill", title: "Rest")
            }
            .padding(.top, 18)
        }
        .frame(maxWidth: .infinity)
    }
}

public struct ScoreChip: View {
    public let icon: String
    public let title: String

    public init(icon: String, title: String) {
        self.icon = icon
        self.title = title
    }

    public var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Capsule().fill(Color.black.opacity(0.28))
                Capsule()
                    .strokeBorder(
                        Color.white.opacity(0.18),
                        style: StrokeStyle(lineWidth: 1.6, dash: [5, 3.5])
                    )
                HStack(spacing: 8) {
                    Image(systemName: icon)
                        .font(.system(size: 17))
                        .foregroundStyle(Color.white.opacity(0.75))
                    // Blurred placeholder while the score is "analyzing"
                    Capsule()
                        .fill(Color(white: 0.55).opacity(0.5))
                        .frame(width: 20, height: 15)
                        .blur(radius: 5)
                }
            }
            .frame(width: 74, height: 42)

            Text(title)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Color.white.opacity(0.6))
        }
    }
}
