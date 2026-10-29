//
//  EyeShieldActivityWidget.swift
//  Lucid2.0
//
//  Created by Antigravity on 14/10/26.
//

import SwiftUI
import WidgetKit
import ActivityKit

// MARK: - 1. Activity Attributes & State
public struct EyeShieldAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable, Sendable {
        public var breakEndTime: Date
        public var isBreakActive: Bool
        public var totalSeconds: Int
        public var secondsRemaining: Int
        public var isCameraVerified: Bool
        public var breakCountToday: Int
        public var statusMessage: String
        
        public init(
            breakEndTime: Date,
            isBreakActive: Bool,
            totalSeconds: Int,
            secondsRemaining: Int,
            isCameraVerified: Bool,
            breakCountToday: Int,
            statusMessage: String
        ) {
            self.breakEndTime = breakEndTime
            self.isBreakActive = isBreakActive
            self.totalSeconds = totalSeconds
            self.secondsRemaining = secondsRemaining
            self.isCameraVerified = isCameraVerified
            self.breakCountToday = breakCountToday
            self.statusMessage = statusMessage
        }
    }
    
    public var sessionTitle: String
    
    public init(sessionTitle: String = "20-20-20 Eye Shield") {
        self.sessionTitle = sessionTitle
    }
}

// MARK: - 2. Modular Subviews

/// Mini Sacred Mandala Glyph for compact and minimal Dynamic Island presentations
public struct MiniMandalaIcon: View {
    public var isGlowing: Bool = true
    
    public init(isGlowing: Bool = true) {
        self.isGlowing = isGlowing
    }
    
    public var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Palette.amber.opacity(0.8), Palette.ember.opacity(0.4), .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: 11
                    )
                )
                .frame(width: 22, height: 22)
            
            Image(systemName: "circle.hexagongrid.fill")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(Palette.honey)
        }
    }
}

public struct EyeShieldCompactLeadingView: View {
    public var body: some View {
        MiniMandalaIcon()
            .padding(.leading, 4)
    }
}

public struct EyeShieldCompactTrailingView: View {
    public let state: EyeShieldAttributes.ContentState
    
    public var body: some View {
        Text("\(state.secondsRemaining)s")
            .font(.system(size: 13, weight: .bold, design: .rounded))
            .foregroundStyle(state.isCameraVerified ? Color.brandMint : Palette.amber)
            .padding(.trailing, 4)
    }
}

public struct EyeShieldExpandedContentView: View {
    public let state: EyeShieldAttributes.ContentState
    
    public var body: some View {
        VStack(spacing: 10) {
            // Header Row
            HStack(spacing: 8) {
                MiniMandalaIcon()
                
                VStack(alignment: .leading, spacing: 1) {
                    Text("20-20-20 Eye Shield")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    
                    Text("\(state.breakCountToday) completed today")
                        .font(.system(size: 11))
                        .foregroundStyle(Color.white.opacity(0.6))
                }
                
                Spacer()
                
                // Verification Badge
                if state.isCameraVerified {
                    HStack(spacing: 4) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 10))
                        Text("20+ ft Verified")
                            .font(.system(size: 11, weight: .bold))
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.brandMint.opacity(0.2))
                    .foregroundStyle(Color.brandMint)
                    .clipShape(Capsule())
                } else {
                    Text("\(state.secondsRemaining)s left")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundStyle(Palette.amber)
                }
            }
            .padding(.horizontal, 8)
            .padding(.top, 4)
            
            // Subtitle & Guidance
            VStack(alignment: .leading, spacing: 6) {
                Text(state.statusMessage)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color.white.opacity(0.85))
                
                // Animated Progress Bar
                GeometryReader { geo in
                    let fraction = max(0.0, min(1.0, 1.0 - Double(state.secondsRemaining) / Double(max(1, state.totalSeconds))))
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.white.opacity(0.12))
                            .frame(height: 5)
                        
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [Palette.honey, Palette.amber, Palette.ember],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geo.size.width * CGFloat(fraction), height: 5)
                    }
                }
                .frame(height: 5)
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 6)
        }
    }
}

public struct EyeShieldLockScreenView: View {
    public let state: EyeShieldAttributes.ContentState
    
    public var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Palette.cardTop)
                    .frame(width: 52, height: 52)
                
                MiniMandalaIcon()
                    .scaleEffect(1.4)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("20-20-20 Eye Break")
                        .font(.system(.headline, design: .rounded).weight(.bold))
                        .foregroundStyle(.white)
                    
                    Spacer()
                    
                    Text("\(state.secondsRemaining)s")
                        .font(.system(.subheadline, design: .rounded).weight(.bold))
                        .foregroundStyle(Palette.amber)
                }
                
                Text(state.statusMessage)
                    .font(.caption)
                    .foregroundStyle(Color.white.opacity(0.75))
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(LinearGradient(colors: [Palette.cardTop, Palette.cardBottom], startPoint: .top, endPoint: .bottom))
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.1), lineWidth: 1))
        )
    }
}

// MARK: - 3. Dynamic Island Widget Configuration
public struct EyeShieldActivityWidget: Widget {
    public init() {}
    
    public var body: some WidgetConfiguration {
        ActivityConfiguration(for: EyeShieldAttributes.self) { context in
            EyeShieldLockScreenView(state: context.state)
        } dynamicIsland: { context in
            DynamicIsland {
                // EXPANDED
                DynamicIslandExpandedRegion(.leading) {
                    EyeShieldCompactLeadingView()
                        .padding(.leading, 8)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    EyeShieldCompactTrailingView(state: context.state)
                        .padding(.trailing, 8)
                }
                DynamicIslandExpandedRegion(.center) {
                    Text("20-20-20 Shield")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.white)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    EyeShieldExpandedContentView(state: context.state)
                }
            } compactLeading: {
                EyeShieldCompactLeadingView()
            } compactTrailing: {
                EyeShieldCompactTrailingView(state: context.state)
            } minimal: {
                MiniMandalaIcon()
            }
        }
    }
}

// MARK: - 4. Previews
#Preview("Dynamic Island - Expanded") {
    ZStack {
        Color.black
        EyeShieldExpandedContentView(
            state: EyeShieldAttributes.ContentState(
                breakEndTime: Date().addingTimeInterval(14),
                isBreakActive: true,
                totalSeconds: 20,
                secondsRemaining: 14,
                isCameraVerified: true,
                breakCountToday: 3,
                statusMessage: "Resting ciliary muscles (20+ ft focus)"
            )
        )
        .padding()
    }
    .frame(width: 360, height: 160)
    .clipShape(RoundedRectangle(cornerRadius: 38, style: .continuous))
    .preferredColorScheme(.dark)
}

#Preview("Dynamic Island - Compact") {
    HStack(spacing: 8) {
        EyeShieldCompactLeadingView()
        Spacer()
        EyeShieldCompactTrailingView(
            state: EyeShieldAttributes.ContentState(
                breakEndTime: Date().addingTimeInterval(14),
                isBreakActive: true,
                totalSeconds: 20,
                secondsRemaining: 14,
                isCameraVerified: false,
                breakCountToday: 3,
                statusMessage: "Look 20 feet away"
            )
        )
    }
    .frame(width: 220, height: 37)
    .background(Color.black)
    .clipShape(Capsule())
    .preferredColorScheme(.dark)
}

#Preview("Dynamic Island - Minimal") {
    MiniMandalaIcon()
        .frame(width: 37, height: 37)
        .background(Color.black)
        .clipShape(Circle())
        .padding()
        .preferredColorScheme(.dark)
}

#Preview("Lock Screen Banner") {
    EyeShieldLockScreenView(
        state: EyeShieldAttributes.ContentState(
            breakEndTime: Date().addingTimeInterval(14),
            isBreakActive: true,
            totalSeconds: 20,
            secondsRemaining: 14,
            isCameraVerified: true,
            breakCountToday: 3,
            statusMessage: "Ciliary muscles resting • Gaze verified (20+ ft)"
        )
    )
    .padding()
    .preferredColorScheme(.dark)
}

#Preview("Dynamic Island - All States Comparison") {
    VStack(spacing: 24) {
        Text("Dynamic Island & Live Activity Presentations")
            .font(.caption)
            .foregroundStyle(.secondary)

        // Expanded
        ZStack {
            Color.black
            EyeShieldExpandedContentView(
                state: EyeShieldAttributes.ContentState(
                    breakEndTime: Date().addingTimeInterval(14),
                    isBreakActive: true,
                    totalSeconds: 20,
                    secondsRemaining: 14,
                    isCameraVerified: true,
                    breakCountToday: 3,
                    statusMessage: "Resting ciliary muscles (20+ ft focus)"
                )
            )
            .padding()
        }
        .frame(width: 360, height: 160)
        .clipShape(RoundedRectangle(cornerRadius: 38, style: .continuous))

        // Compact
        HStack(spacing: 8) {
            EyeShieldCompactLeadingView()
            Spacer()
            EyeShieldCompactTrailingView(
                state: EyeShieldAttributes.ContentState(
                    breakEndTime: Date().addingTimeInterval(14),
                    isBreakActive: true,
                    totalSeconds: 20,
                    secondsRemaining: 14,
                    isCameraVerified: true,
                    breakCountToday: 3,
                    statusMessage: "Look 20 feet away"
                )
            )
        }
        .frame(width: 220, height: 37)
        .background(Color.black)
        .clipShape(Capsule())

        // Minimal
        MiniMandalaIcon()
            .frame(width: 37, height: 37)
            .background(Color.black)
            .clipShape(Circle())

        // Lock Screen Banner
        EyeShieldLockScreenView(
            state: EyeShieldAttributes.ContentState(
                breakEndTime: Date().addingTimeInterval(14),
                isBreakActive: true,
                totalSeconds: 20,
                secondsRemaining: 14,
                isCameraVerified: true,
                breakCountToday: 3,
                statusMessage: "Ciliary muscles resting • Gaze verified (20+ ft)"
            )
        )
    }
    .padding()
    .background(Color(white: 0.08))
    .preferredColorScheme(.dark)
}
