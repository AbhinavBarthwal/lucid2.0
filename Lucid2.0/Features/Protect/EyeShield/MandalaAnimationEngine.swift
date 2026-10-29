//
//  MandalaAnimationEngine.swift
//  Lucid2.0
//
//  Created by Antigravity on 14/10/26.
//

import SwiftUI
import Observation

/// The primary state and mathematics engine for the 20-20-20 Mandala animation.
/// Controls multi-layer rotations, breathing scale curves, chromatic journeys, petal apertures,
/// particle dynamics, and state transitions at 60fps.
@Observable
public final class MandalaAnimationEngine {
    
    // MARK: - States
    public enum State: Equatable, Sendable {
        case entering
        case breathing             // Active break (unverified or looking away)
        case verified              // Camera confirms gaze 20+ ft away (mint/teal tint)
        case nudge(count: Int)     // Camera detects eyes on screen (amber alert)
        case blooming              // Break completed celebration
        case exiting
    }
    
    // MARK: - State Properties
    public var state: State = .entering
    
    // MARK: - Breathing Parameters
    public var breathProgress: Double = 0.0          // 0.0 ... 1.0 within current breath
    public var breathCycleDuration: Double = 8.0     // Seconds per breath (8s default, 10s in verified)
    private var previousBreathProgress: Double = 0.0
    
    // MARK: - Scale Parameters
    public var baseScale: Double = 1.0               // Driven by state (0.65 in nudge, 1.0 normal)
    public var breathScale: Double = 0.60            // Oscillates 0.60 ... 1.15
    public var burstScale: Double = 1.0              // Transient pops (1.05 verified, 1.35 bloom)
    
    public var combinedScale: Double {
        baseScale * breathScale * burstScale
    }
    
    // MARK: - Layer Rotations (in Radians)
    // 0: Outer ring (48 circles)
    // 1: Middle ring (32 teardrops)
    // 2: Inner ring (16 diamonds)
    // 3: Petal layers (3 nested rings of 8 petals)
    // 4: Radiating lines (24 geometric rays)
    public var layerRotations: [Double] = [0.0, 0.0, 0.0, 0.0, 0.0]
    
    // Base speeds in radians per second
    public var layerSpeeds: [Double] = [
        0.5 * (.pi / 180.0) * 60.0,   // ~0.52 rad/s Clockwise
        -0.35 * (.pi / 180.0) * 60.0, // ~-0.37 rad/s Counter-Clockwise
        0.2 * (.pi / 180.0) * 60.0,   // ~0.21 rad/s Clockwise
        -0.1 * (.pi / 180.0) * 60.0,  // ~-0.10 rad/s Counter-Clockwise
        0.05 * (.pi / 180.0) * 60.0   // ~0.05 rad/s Clockwise
    ]
    
    public var speedMultiplier: Double = 1.0
    public var isFrozen: Bool = false
    
    // MARK: - Petal Aperture
    public var petalApertureAngle: Angle = .degrees(15.0) // 15° closed bud to 45° open
    
    // MARK: - Glow Aura
    public var glowOpacity: Double = 0.20
    public var glowColor: Color = Palette.blobGlow
    
    // MARK: - Color Tint Override
    public var stateColorOverride: Color? = nil
    public var colorTransitionProgress: Double = 0.0
    
    // MARK: - Progressive Complexity (Elapsed Time in Session)
    public var sessionElapsedSeconds: Double = 0.0
    
    // Complexity layer reveals:
    public var showMiddleRing: Bool { sessionElapsedSeconds >= 2.0 }
    public var showInnerRing: Bool { sessionElapsedSeconds >= 5.0 }
    public var showRadiatingLines: Bool { sessionElapsedSeconds >= 8.0 }
    public var showOrbitingParticles: Bool { sessionElapsedSeconds >= 14.0 || state == .blooming }
    
    // MARK: - Orbiting Particles for Celebration
    public struct SparkleParticle: Identifiable, Sendable {
        public let id: Int
        public var angle: Double
        public var radius: Double
        public var size: Double
        public var opacity: Double
        public var speed: Double
    }
    
    public var particles: [SparkleParticle] = []
    
    // MARK: - Initialization
    public init() {
        setupParticles()
    }
    
    private func setupParticles() {
        particles = (0..<24).map { i in
            SparkleParticle(
                id: i,
                angle: Double(i) * (.pi * 2.0 / 24.0),
                radius: Double.random(in: 120...220),
                size: Double.random(in: 2...5),
                opacity: Double.random(in: 0.4...0.9),
                speed: Double.random(in: 0.4...1.2)
            )
        }
    }
    
    // MARK: - Per-Frame Update (called from TimelineView)
    public func update(deltaTime: Double) {
        sessionElapsedSeconds += deltaTime
        
        // Update particles rotation
        if showOrbitingParticles {
            for i in 0..<particles.count {
                particles[i].angle += particles[i].speed * deltaTime
            }
        }
        
        guard !isFrozen else { return }
        
        // 1. Advance Breath Cycle
        previousBreathProgress = breathProgress
        breathProgress += deltaTime / breathCycleDuration
        if breathProgress >= 1.0 {
            breathProgress = breathProgress.truncatingRemainder(dividingBy: 1.0)
            // Flip inner ring direction at each full cycle for continuous variety
            layerSpeeds[2] = -layerSpeeds[2]
        }
        
        // 2. Compute Breathing Scale using natural asymmetric curves
        let t = breathProgress
        if t < 0.5 {
            // Inhale (0.0 to 0.5): 0.60 -> 1.15
            let progressInInhale = t * 2.0
            // Smooth ease in-out
            let eased = smoothStep(progressInInhale)
            breathScale = 0.60 + (1.15 - 0.60) * eased
        } else {
            // Exhale (0.5 to 1.0): 1.15 -> 0.60
            let progressInExhale = (t - 0.5) * 2.0
            let eased = smoothStep(progressInExhale)
            breathScale = 1.15 - (1.15 - 0.60) * eased
        }
        
        // 3. Rotation Speed Modulation (tied to breath cycle: faster at peak, slower at trough)
        let rotationMod = 0.35 + 1.65 * sin(breathProgress * .pi)
        let dampingFactors: [Double] = [1.0, 0.90, 0.75, 0.60, 0.35]
        
        for i in 0..<layerRotations.count {
            let step = layerSpeeds[i] * rotationMod * dampingFactors[i] * speedMultiplier * deltaTime
            layerRotations[i] += step
        }
        
        // 4. Petal Aperture
        if state != .blooming {
            let apertureT = sin(breathProgress * .pi)
            petalApertureAngle = .degrees(15.0 + 30.0 * apertureT) // 15° to 45°
        }
        
        // 5. Glow Aura Opacity Pulse
        if state != .nudge(count: 1) && state != .nudge(count: 2) && state != .nudge(count: 3) {
            glowOpacity = 0.18 + 0.28 * sin(breathProgress * .pi)
        }
        
        // 6. Rhythmic Haptic Pulse
        Task { @MainActor in
            MandalaHapticEngine.shared.tick(
                breathProgress: self.breathProgress,
                previousProgress: self.previousBreathProgress
            )
        }
    }
    
    // MARK: - State Machine Transitions
    
    public func transitionTo(_ newState: State) {
        guard newState != state else { return }
        self.state = newState
        
        switch newState {
        case .entering:
            isFrozen = false
            baseScale = 1.0
            burstScale = 0.0
            withAnimation(.spring(response: 0.9, dampingFraction: 0.75)) {
                self.burstScale = 1.0
            }
            Task { @MainActor in
                MandalaHapticEngine.shared.breakTriggered()
            }
            
        case .breathing:
            isFrozen = false
            withAnimation(.easeInOut(duration: 0.8)) {
                self.baseScale = 1.0
                self.glowColor = Palette.blobGlow
                self.breathCycleDuration = 8.0
                self.stateColorOverride = nil
                self.colorTransitionProgress = 0.0
            }
            
        case .verified:
            isFrozen = false
            withAnimation(.easeInOut(duration: 0.8)) {
                self.baseScale = 1.0
                self.glowColor = .brandMint
                self.breathCycleDuration = 10.0 // Slower, relaxed cadence
                self.burstScale = 1.05
                self.stateColorOverride = nil
            }
            // Reverse outer ring direction to give visual affirmation "click"
            layerSpeeds[0] = -layerSpeeds[0]
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) {
                    self.burstScale = 1.0
                }
            }
            Task { @MainActor in
                MandalaHapticEngine.shared.gazeVerified()
            }
            
        case .nudge(let count):
            isFrozen = true
            withAnimation(.easeOut(duration: 0.35)) {
                self.baseScale = 0.65 // Sharp contract
                self.glowColor = Palette.amber
                self.glowOpacity = 0.45
                self.stateColorOverride = Palette.amber
                self.colorTransitionProgress = 1.0
            }
            
            Task { @MainActor in
                switch count {
                case 1:
                    MandalaHapticEngine.shared.nudge(.gentle)
                case 2:
                    MandalaHapticEngine.shared.nudge(.firm)
                default:
                    MandalaHapticEngine.shared.nudge(.insistent)
                }
            }
            
        case .blooming:
            isFrozen = false
            speedMultiplier = 3.0
            withAnimation(.spring(response: 0.45, dampingFraction: 0.55)) {
                self.burstScale = 1.35
                self.petalApertureAngle = .degrees(60.0) // Full blossom
                self.glowColor = Palette.honey
                self.glowOpacity = 0.55
            }
            
            Task { @MainActor in
                MandalaHapticEngine.shared.celebration()
            }
            
            // Decelerate and settle back
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                withAnimation(.easeOut(duration: 1.8)) {
                    self.speedMultiplier = 0.2
                    self.burstScale = 1.0
                }
            }
            
        case .exiting:
            withAnimation(.easeIn(duration: 0.5)) {
                self.burstScale = 0.0
            }
        }
    }
    
    // MARK: - Mathematical Helpers
    private func smoothStep(_ t: Double) -> Double {
        let clamped = max(0.0, min(1.0, t))
        return clamped * clamped * (3.0 - 2.0 * clamped)
    }
}
