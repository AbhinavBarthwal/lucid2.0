//
//  MandalaBreakView.swift
//  Lucid2.0
//
//  Created by Antigravity on 14/10/26.
//

import SwiftUI

/// Immersive full-screen 20-20-20 break session view.
/// Coordinates the sacred geometry MandalaView, ARKit gaze verification, countdown progress,
/// breathing instructions, and Lucid Score rewards.
public struct MandalaBreakView: View {
    @Environment(\.dismiss) private var dismiss
    
    @State private var service = EyeShieldService.shared
    @State private var gazeTracker = GazeTracker.shared
    @State private var animationEngine = MandalaAnimationEngine()
    
    // Timer state
    @State private var remainingSeconds: Double = 20.0
    @State private var totalBreakSeconds: Double = 20.0
    @State private var isCompleted: Bool = false
    @State private var sessionTimer: Timer?
    @State private var nudgeCount: Int = 0
    @State private var wasEverVerified: Bool = false
    
    // Audio chime player or haptic trigger
    @State private var showScoreAward: Bool = false
    
    public init() {}
    
    public var body: some View {
        ZStack {
            // Immersive Deep Dark Background
            Palette.inkBottom.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // MARK: - Top Navigation & Status Bar
                topBarView
                    .padding(.horizontal, 24)
                    .padding(.top, 16)
                
                Spacer(minLength: 12)
                
                // MARK: - Instruction & Breathing Guide
                instructionView
                    .padding(.horizontal, 32)
                
                Spacer(minLength: 16)
                
                // MARK: - Center Sacred Geometry Mandala & Progress Ring
                ZStack {
                    // Outer Circular Progress Ring
                    Circle()
                        .stroke(Color.white.opacity(0.10), lineWidth: 4)
                        .frame(width: 310, height: 310)
                    
                    Circle()
                        .trim(from: 0, to: progressFraction)
                        .stroke(
                            ringGradient,
                            style: StrokeStyle(lineWidth: 4, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                        .frame(width: 310, height: 310)
                        .animation(.linear(duration: 0.1), value: progressFraction)
                    
                    // Canvas-rendered 8-layer animated Mandala
                    MandalaView(engine: animationEngine)
                        .frame(width: 290, height: 290)
                }
                .frame(width: 320, height: 320)
                
                Spacer(minLength: 20)
                
                // MARK: - Countdown Number & Subtitle
                countdownView
                
                Spacer(minLength: 16)
                
                // MARK: - Bottom Action Buttons
                bottomActionView
                    .padding(.horizontal, 24)
                    .padding(.bottom, 36)
            }
        }
        .onAppear {
            setupSession()
        }
        .onDisappear {
            teardownSession()
        }
    }
    
    // MARK: - Progress Fraction (0.0 to 1.0)
    private var progressFraction: CGFloat {
        guard totalBreakSeconds > 0 else { return 1.0 }
        return CGFloat(1.0 - (remainingSeconds / totalBreakSeconds))
    }
    
    private var ringGradient: AngularGradient {
        if animationEngine.state == .nudge(count: 1) || animationEngine.state == .nudge(count: 2) || animationEngine.state == .nudge(count: 3) {
            return AngularGradient(
                colors: [Palette.ember, Palette.amber, Palette.ember],
                center: .center
            )
        } else if animationEngine.state == .verified {
            return AngularGradient(
                colors: [Color.brandMint, Color.brandDarkMint, Color.brandMint],
                center: .center
            )
        } else {
            return AngularGradient(
                colors: [Palette.honey, Palette.amber, Palette.ember, Palette.honey],
                center: .center
            )
        }
    }
    
    // MARK: - Top Bar View
    private var topBarView: some View {
        HStack {
            // Dismiss / Skip button
            Button {
                handleSkip()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.7))
                    .frame(width: 36, height: 36)
                    .background(Color.white.opacity(0.1))
                    .clipShape(Circle())
            }
            
            Spacer()
            
            // Gaze Verification Status Pill
            verificationPillView
        }
    }
    
    // MARK: - Verification Pill View
    private var verificationPillView: some View {
        HStack(spacing: 6) {
            if !service.isGazeVerificationEnabled || !gazeTracker.isCameraAvailable {
                Image(systemName: "eye.fill")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.5))
                Text("Focus 20+ ft away")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.white.opacity(0.7))
            } else if gazeTracker.isLookingAway {
                Image(systemName: "checkmark.circle.fill")
                    .font(.caption2)
                    .foregroundStyle(.brandMint)
                Text("Gaze Verified (20+ ft)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.brandMint)
            } else if gazeTracker.isLookingAtScreen {
                Image(systemName: "exclamationmark.circle.fill")
                    .font(.caption2)
                    .foregroundStyle(Palette.amber)
                Text("Eyes on Screen")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Palette.amber)
            } else {
                Image(systemName: "camera.viewfinder")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.6))
                Text("Calibrating...")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.white.opacity(0.7))
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(pillBackgroundColor)
                .overlay(
                    Capsule()
                        .stroke(pillBorderColor, lineWidth: 1)
                )
        )
    }
    
    private var pillBackgroundColor: Color {
        if gazeTracker.isLookingAway {
            return Color.brandMint.opacity(0.12)
        } else if gazeTracker.isLookingAtScreen {
            return Palette.amber.opacity(0.15)
        } else {
            return Color.white.opacity(0.06)
        }
    }
    
    private var pillBorderColor: Color {
        if gazeTracker.isLookingAway {
            return Color.brandMint.opacity(0.3)
        } else if gazeTracker.isLookingAtScreen {
            return Palette.amber.opacity(0.4)
        } else {
            return Color.white.opacity(0.12)
        }
    }
    
    // MARK: - Instruction & Breathing Guide
    private var instructionView: some View {
        VStack(spacing: 8) {
            if isCompleted {
                Text("Break Complete ✨")
                    .font(.system(.title2, design: .rounded).weight(.bold))
                    .foregroundStyle(.white)
                    .transition(.scale.combined(with: .opacity))
                
                Text("Ciliary muscle tone restored. Great discipline!")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.75))
            } else if animationEngine.state == .nudge(count: 1) || animationEngine.state == .nudge(count: 2) || animationEngine.state == .nudge(count: 3) {
                Text("Look Away to Continue")
                    .font(.system(.title3, design: .rounded).weight(.bold))
                    .foregroundStyle(Palette.amber)
                
                Text("Focus past your device on an object at least 20 feet away.")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.75))
                    .multilineTextAlignment(.center)
            } else if animationEngine.state == .verified {
                Text("Keep Looking Away...")
                    .font(.system(.title3, design: .rounded).weight(.bold))
                    .foregroundStyle(.brandMint)
                
                Text(breathingCueText)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white.opacity(0.85))
            } else {
                Text("Look 20 Feet Away")
                    .font(.system(.title3, design: .rounded).weight(.bold))
                    .foregroundStyle(.white)
                
                Text(breathingCueText)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white.opacity(0.85))
            }
        }
        .multilineTextAlignment(.center)
        .frame(minHeight: 56)
    }
    
    private var breathingCueText: String {
        let t = animationEngine.breathProgress
        if t < 0.5 {
            return "Inhale deeply as the mandala expands..."
        } else {
            return "Exhale gently as the mandala contracts..."
        }
    }
    
    // MARK: - Countdown View
    private var countdownView: some View {
        VStack(spacing: 6) {
            if isCompleted {
                if showScoreAward {
                    HStack(spacing: 8) {
                        Image(systemName: "sparkles")
                            .foregroundStyle(Palette.amber)
                        Text("+2 Lucid Rest Score")
                            .font(.system(.headline, design: .rounded).weight(.bold))
                            .foregroundStyle(Palette.amber)
                        if wasEverVerified {
                            Text("+1 Camera")
                                .font(.caption.weight(.bold))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.brandMint.opacity(0.2))
                                .foregroundStyle(Color.brandMint)
                                .clipShape(Capsule())
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.white.opacity(0.08))
                    .clipShape(Capsule())
                    .transition(.scale.combined(with: .opacity))
                }
            } else {
                Text("\(Int(ceil(remainingSeconds)))")
                    .font(.system(size: 46, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .contentTransition(.numericText())
                
                Text("seconds of distant focus")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.6))
            }
        }
        .frame(height: 70)
    }
    
    // MARK: - Bottom Action View
    private var bottomActionView: some View {
        VStack(spacing: 12) {
            if isCompleted {
                Button {
                    handleDone()
                } label: {
                    Text("Resume")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(Palette.warmGradient)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
            } else {
                Button {
                    handleSkip()
                } label: {
                    Text("Skip Break")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.6))
                        .frame(height: 44)
                }
            }
        }
    }
    
    // MARK: - Session Control Logic
    
    private func setupSession() {
        totalBreakSeconds = Double(service.breakDurationSeconds)
        remainingSeconds = totalBreakSeconds
        isCompleted = false
        nudgeCount = 0
        wasEverVerified = false
        showScoreAward = false
        
        animationEngine.transitionTo(.entering)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            animationEngine.transitionTo(.breathing)
        }
        
        // Start ARKit Gaze Tracking if enabled
        if service.isGazeVerificationEnabled {
            gazeTracker.startTracking()
        }
        
        // Start Countdown Timer
        sessionTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [self] _ in
            evaluateTimerTick()
        }
    }
    
    private func teardownSession() {
        sessionTimer?.invalidate()
        sessionTimer = nil
        gazeTracker.stopTracking()
    }
    
    private func evaluateTimerTick() {
        guard !isCompleted else { return }
        
        // Check Gaze State
        if service.isGazeVerificationEnabled && gazeTracker.isCameraAvailable && gazeTracker.isPermissionGranted {
            if gazeTracker.isLookingAtScreen {
                // User looking at screen -> pause timer, nudge!
                if animationEngine.state != .nudge(count: nudgeCount) {
                    nudgeCount += 1
                    animationEngine.transitionTo(.nudge(count: nudgeCount))
                }
                return // Pause countdown
            } else if gazeTracker.isLookingAway {
                // User confirmed looking away
                wasEverVerified = true
                if animationEngine.state != .verified {
                    animationEngine.transitionTo(.verified)
                }
            } else {
                // In between / unverified
                if animationEngine.state != .breathing && animationEngine.state != .verified {
                    animationEngine.transitionTo(.breathing)
                }
            }
        }
        
        // Decrement remaining time
        let prevInt = Int(ceil(remainingSeconds))
        if remainingSeconds > 0.1 {
            remainingSeconds -= 0.1
        } else {
            remainingSeconds = 0
            completeBreak()
        }
        
        let newInt = Int(ceil(remainingSeconds))
        if newInt != prevInt {
            let msg = gazeTracker.isLookingAway ? "Gaze Verified (20+ ft)" : "Look 20 feet away into distance"
            service.updateLiveActivity(
                secondsRemaining: newInt,
                isCameraVerified: gazeTracker.isLookingAway,
                message: msg
            )
        }
    }
    
    private func completeBreak() {
        guard !isCompleted else { return }
        isCompleted = true
        sessionTimer?.invalidate()
        sessionTimer = nil
        
        animationEngine.transitionTo(.blooming)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                showScoreAward = true
            }
        }
    }
    
    private func handleDone() {
        animationEngine.transitionTo(.exiting)
        service.recordBreakCompleted(cameraVerified: wasEverVerified)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            dismiss()
        }
    }
    
    private func handleSkip() {
        animationEngine.transitionTo(.exiting)
        service.recordBreakSkipped()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            dismiss()
        }
    }
}

// MARK: - Previews
#Preview("Mandala Break Session Full Screen") {
    MandalaBreakView()
        .preferredColorScheme(.dark)
}
