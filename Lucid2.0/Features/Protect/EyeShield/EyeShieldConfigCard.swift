//
//  EyeShieldConfigCard.swift
//  Lucid2.0
//
//  Created by Antigravity on 14/10/26.
//

import SwiftUI

/// Comprehensive configuration and status card for the 20-20-20 Eye Shield protocol in the Protect tab.
/// Displays next break countdown, daily progress dots, gaze verification toggle, duration selector, and test launcher.
public struct EyeShieldConfigCard: View {
    @State private var service = EyeShieldService.shared
    @State private var showingBreakSession: Bool = false
    
    public init() {}
    
    public var body: some View {
        VStack(spacing: 20) {
            // MARK: - Card Header
            headerRow
            
            // MARK: - Next Break Status & Immediate Action
            statusCountdownRow
            
            // MARK: - Daily Goal Progress Dots
            dailyProgressRow
            
            Divider()
                .overlay(Color.white.opacity(0.08))
            
            // MARK: - Controls & Settings
            controlsSection
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(
                    LinearGradient(
                        colors: [Palette.cardTop, Palette.cardBottom],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 22)
                        .stroke(Color.white.opacity(0.09), lineWidth: 1)
                )
        )
        .fullScreenCover(isPresented: $showingBreakSession) {
            MandalaBreakView()
        }
    }
    
    // MARK: - Header Row
    private var headerRow: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Palette.amber.opacity(0.15))
                    .frame(width: 44, height: 44)
                
                Image(systemName: "eye.trianglebadge.exclamationmark.fill")
                    .font(.system(size: 20))
                    .foregroundStyle(Palette.warmGradient)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text("20-20-20 Eye Shield")
                    .font(.system(.headline, design: .rounded).weight(.bold))
                    .foregroundStyle(.white)
                
                Text("Micro-rests for digital eye strain")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.6))
            }
            
            Spacer()
            
            Toggle("", isOn: $service.isShieldActive)
                .labelsHidden()
                .tint(Palette.amber)
        }
    }
    
    // MARK: - Next Break Countdown & Trigger Row
    private var statusCountdownRow: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("NEXT BREAK IN")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Palette.amber)
                    .tracking(1)
                
                Text(service.isShieldActive ? service.formattedTimeRemaining : "Paused")
                    .font(.system(size: 32, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
            }
            
            Spacer()
            
            Button {
                showingBreakSession = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "play.fill")
                        .font(.caption.weight(.bold))
                    Text("Take Break")
                        .font(.subheadline.weight(.bold))
                }
                .foregroundStyle(.black)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Palette.warmGradient)
                .clipShape(Capsule())
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.04))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.06), lineWidth: 1)
                )
        )
    }
    
    // MARK: - Daily Goal Progress Dots
    private var dailyProgressRow: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Today's Rest Breaks")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.8))
                
                Spacer()
                
                Text("\(service.completedBreaksToday) of \(service.dailyGoal) done")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Palette.amber)
            }
            
            HStack(spacing: 8) {
                ForEach(0..<service.dailyGoal, id: \.self) { index in
                    let isFilled = index < service.completedBreaksToday
                    Circle()
                        .fill(isFilled ? Palette.amber : Color.white.opacity(0.12))
                        .frame(height: 12)
                        .overlay(
                            Circle()
                                .stroke(isFilled ? Palette.honey : Color.clear, lineWidth: 1)
                        )
                        .shadow(color: isFilled ? Palette.blobGlow.opacity(0.5) : Color.clear, radius: 4)
                }
            }
        }
    }
    
    // MARK: - Controls Section
    private var controlsSection: some View {
        VStack(spacing: 14) {
            // Break Duration Stepper
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Break Duration")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                    Text("Duration of distant gaze")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.5))
                }
                
                Spacer()
                
                HStack(spacing: 12) {
                    Button {
                        if service.breakDurationSeconds > EyeShieldService.minBreakDuration {
                            service.breakDurationSeconds -= 5
                        }
                    } label: {
                        Image(systemName: "minus")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(.white.opacity(0.8))
                            .frame(width: 28, height: 28)
                            .background(Color.white.opacity(0.08))
                            .clipShape(Circle())
                    }
                    .disabled(service.breakDurationSeconds <= EyeShieldService.minBreakDuration)
                    
                    Text("\(service.breakDurationSeconds)s")
                        .font(.system(.subheadline, design: .rounded).weight(.bold))
                        .foregroundStyle(Palette.amber)
                        .frame(minWidth: 32)
                    
                    Button {
                        if service.breakDurationSeconds < EyeShieldService.maxBreakDuration {
                            service.breakDurationSeconds += 5
                        }
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(.white.opacity(0.8))
                            .frame(width: 28, height: 28)
                            .background(Color.white.opacity(0.08))
                            .clipShape(Circle())
                    }
                    .disabled(service.breakDurationSeconds >= EyeShieldService.maxBreakDuration)
                }
            }
            
            // ARKit Gaze Tracking Toggle
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text("TrueDepth Camera Verification")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white)
                        
                        Text("BONUS")
                            .font(.system(size: 8, weight: .heavy))
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(Color.brandMint.opacity(0.2))
                            .foregroundStyle(Color.brandMint)
                            .clipShape(Capsule())
                    }
                    Text("Confirms you look 20+ ft away (+1 Score)")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.5))
                }
                
                Spacer()
                
                Toggle("", isOn: $service.isGazeVerificationEnabled)
                    .labelsHidden()
                    .tint(Palette.amber)
            }
            
            // Haptic Heartbeat Toggle
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Haptic Breathing Guide")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                    Text("Rhythmic pulses synced to mandala")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.5))
                }
                
                Spacer()
                
                Toggle("", isOn: $service.isHapticsEnabled)
                    .labelsHidden()
                    .tint(Palette.amber)
            }
            
            // Sound Chime Toggle
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Break Chime")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                    Text("Gentle bell when break starts and ends")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.5))
                }
                
                Spacer()
                
                Toggle("", isOn: $service.isSoundEnabled)
                    .labelsHidden()
                    .tint(Palette.amber)
            }
        }
    }
}

// MARK: - Previews
#Preview("Eye Shield Config Card") {
    ZStack {
        Color.black.ignoresSafeArea()
        ScrollView {
            EyeShieldConfigCard()
                .padding(20)
        }
    }
    .preferredColorScheme(.dark)
}
