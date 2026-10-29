//
//  EyeShieldStatusCard.swift
//  Lucid2.0
//
//  Created by Antigravity on 14/10/26.
//

import SwiftUI

/// Compact status and trigger card for the 20-20-20 Eye Shield, designed for the Home tab feed.
/// Shows countdown to next break, today's break completion, and instant break initiation.
public struct EyeShieldStatusCard: View {
    @State private var service = EyeShieldService.shared
    @State private var showingBreakSession: Bool = false
    
    public init() {}
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Header Row: Shield Icon, Title, and Timer Badge
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "eye.trianglebadge.exclamationmark.fill")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Palette.amber)
                    
                    Text("20-20-20 Eye Shield")
                        .font(.headline)
                        .foregroundStyle(.white)
                }
                
                Spacer()
                
                // Next Break Time Badge
                HStack(spacing: 5) {
                    Image(systemName: "timer")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(Palette.amber)
                    
                    Text(service.isShieldActive ? service.formattedTimeRemaining : "Off")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Color.white.opacity(0.9))
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(
                    Capsule()
                        .fill(Color.white.opacity(0.06))
                        .overlay(Capsule().strokeBorder(Color.white.opacity(0.12), lineWidth: 0.8))
                )
            }
            
            // Subtitle & Progress summary
            HStack {
                Text("Micro-rest to prevent ciliary muscle strain")
                    .font(.subheadline)
                    .foregroundStyle(Color.white.opacity(0.7))
                
                Spacer()
                
                Text("\(service.completedBreaksToday)/\(service.dailyGoal) today")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Palette.amber)
            }
            
            // Primary Call to Action Button
            Button {
                showingBreakSession = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "sparkles")
                        .font(.subheadline.weight(.bold))
                    Text("Take 20s Break")
                        .font(.headline.weight(.bold))
                }
                .foregroundStyle(Color.black)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 44)
                .padding(.vertical, 8)
                .background {
                    RoundedRectangle(cornerRadius: 44, style: .continuous)
                        .fill(Palette.warmGradient)
                        .shadow(color: Palette.ember.opacity(0.35), radius: 10, x: 0, y: 4)
                }
            }
            .buttonStyle(.plain)
        }
        .padding(18)
        .frame(maxWidth: .infinity)
        .cardBackground(top: Palette.cardTop, bottom: Palette.cardBottom, corner: 24)
        .fullScreenCover(isPresented: $showingBreakSession) {
            MandalaBreakView()
        }
    }
}

// MARK: - Previews
#Preview("Eye Shield Status Card (Home Feed)") {
    ZStack {
        Color.black.ignoresSafeArea()
        EyeShieldStatusCard()
            .padding(20)
    }
    .preferredColorScheme(.dark)
}
