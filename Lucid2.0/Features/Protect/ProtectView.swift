//
//  ProtectView.swift
//  Lucid2.0
//
//  Created by Antigravity on 20/09/26.
//

import SwiftUI

public struct ProtectView: View {
    @ScaledMetric(relativeTo: .largeTitle) private var shieldIconSize: CGFloat = 56

    public init() {}

    public var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Care & Protection")
                                .font(.system(.title2, design: .rounded).weight(.bold))
                                .foregroundStyle(.white)

                            Text("Active protocols guarding your visual health")
                                .font(.subheadline)
                                .foregroundStyle(Color.white.opacity(0.65))
                        }

                        Spacer()

                        Image(systemName: "shield.fill")
                            .font(.system(size: 28))
                            .foregroundStyle(Palette.warmGradient)
                    }
                    .padding(.top, 16)
                    .padding(.horizontal, 4)

                    // 1. Hero 20-20-20 Eye Shield Configuration Card
                    EyeShieldConfigCard()

                    // 2. Educational & Scientific Protocol Card
                    VStack(alignment: .leading, spacing: 14) {
                        HStack(spacing: 8) {
                            Image(systemName: "info.circle.fill")
                                .foregroundStyle(Palette.amber)
                            Text("The 20-20-20 Rule")
                                .font(.headline)
                                .foregroundStyle(.white)
                        }

                        Text("Every 20 minutes spent looking at a screen, shift your gaze to an object at least 20 feet away for at least 20 seconds. This allows your eye's ciliary muscles to fully relax from continuous near accommodation, drastically reducing digital eye strain, dryness, and headaches.")
                            .font(.footnote)
                            .foregroundStyle(Color.white.opacity(0.7))
                            .lineSpacing(4)

                        HStack(spacing: 16) {
                            protocolBadge(icon: "clock.arrow.circlepath", title: "Every 20m")
                            protocolBadge(icon: "arrow.up.forward.app", title: "20 Feet")
                            protocolBadge(icon: "timer", title: "20 Secs")
                        }
                        .padding(.top, 4)
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 22)
                            .fill(Color.white.opacity(0.04))
                            .overlay(
                                RoundedRectangle(cornerRadius: 22)
                                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
                            )
                    )
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 120)
            }
        }
    }

    private func protocolBadge(icon: String, title: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption2.weight(.bold))
                .foregroundStyle(Palette.amber)
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white.opacity(0.85))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color.white.opacity(0.06))
        .clipShape(Capsule())
    }
}

#Preview("Care & Protection Tab") {
    ProtectView()
        .preferredColorScheme(.dark)
}
