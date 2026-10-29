//
//  MandalaHapticEngine.swift
//  Lucid2.0
//
//  Created by Antigravity on 14/10/26.
//

import UIKit

/// Haptic choreography engine for the 20-20-20 Mandala exercise.
/// Synchronizes physical sensations to the visual breathing cycle and state transitions.
@MainActor
public final class MandalaHapticEngine {
    public static let shared = MandalaHapticEngine()
    
    public var isEnabled: Bool = true
    
    // Feedback generators
    private let softImpact = UIImpactFeedbackGenerator(style: .soft)
    private let lightImpact = UIImpactFeedbackGenerator(style: .light)
    private let mediumImpact = UIImpactFeedbackGenerator(style: .medium)
    private let heavyImpact = UIImpactFeedbackGenerator(style: .heavy)
    private let rigidImpact = UIImpactFeedbackGenerator(style: .rigid)
    private let selectionFeedback = UISelectionFeedbackGenerator()
    private let notificationFeedback = UINotificationFeedbackGenerator()
    
    // Threshold tracker for 8-step breathing cycle
    private var lastCrossedThreshold: Double = -1.0
    
    private struct HapticStep {
        let threshold: Double
        let style: UIImpactFeedbackGenerator.FeedbackStyle
        let intensity: CGFloat
    }
    
    private let breathingSteps: [HapticStep] = [
        HapticStep(threshold: 0.000, style: .soft,   intensity: 0.4), // Inhale Start (0.0s)
        HapticStep(threshold: 0.125, style: .light,  intensity: 0.3), // Inhale (1.0s)
        HapticStep(threshold: 0.250, style: .light,  intensity: 0.5), // Inhale (2.0s)
        HapticStep(threshold: 0.375, style: .light,  intensity: 0.7), // Inhale (3.0s)
        HapticStep(threshold: 0.500, style: .medium, intensity: 1.0), // Peak Inhale (4.0s) - Strongest
        HapticStep(threshold: 0.625, style: .light,  intensity: 0.5), // Exhale (5.0s)
        HapticStep(threshold: 0.750, style: .light,  intensity: 0.3), // Exhale (6.0s)
        HapticStep(threshold: 0.875, style: .light,  intensity: 0.2)  // Settling (7.0s)
    ]
    
    private init() {
        prepareAll()
    }
    
    public func prepareAll() {
        guard isEnabled else { return }
        softImpact.prepare()
        lightImpact.prepare()
        mediumImpact.prepare()
        rigidImpact.prepare()
        heavyImpact.prepare()
        selectionFeedback.prepare()
        notificationFeedback.prepare()
    }
    
    // MARK: - Frame-by-Frame Breathing Tick
    
    /// Checks if a breathing progress boundary was crossed and triggers subtle rhythmic haptic.
    public func tick(breathProgress: Double, previousProgress: Double) {
        guard isEnabled else { return }
        
        // Handle wrap-around when cycle restarts
        if previousProgress > 0.9 && breathProgress < 0.1 {
            lastCrossedThreshold = -1.0
        }
        
        for step in breathingSteps {
            let t = step.threshold
            let didCross = (previousProgress < t && breathProgress >= t) ||
                           (previousProgress > 0.95 && breathProgress >= 0.0 && t == 0.0)
            
            if didCross && lastCrossedThreshold != t {
                lastCrossedThreshold = t
                triggerImpact(style: step.style, intensity: step.intensity)
                break
            }
        }
    }
    
    private func triggerImpact(style: UIImpactFeedbackGenerator.FeedbackStyle, intensity: CGFloat) {
        switch style {
        case .soft:
            softImpact.impactOccurred(intensity: intensity)
        case .light:
            lightImpact.impactOccurred(intensity: intensity)
        case .medium:
            mediumImpact.impactOccurred(intensity: intensity)
        case .heavy:
            heavyImpact.impactOccurred(intensity: intensity)
        case .rigid:
            rigidImpact.impactOccurred(intensity: intensity)
        @unknown default:
            lightImpact.impactOccurred(intensity: intensity)
        }
    }
    
    // MARK: - State Event Haptics
    
    /// Double knock when break begins ("Time for your 20-20-20 break")
    public func breakTriggered() {
        guard isEnabled else { return }
        mediumImpact.impactOccurred(intensity: 0.8)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
            self?.mediumImpact.impactOccurred(intensity: 1.0)
        }
    }
    
    /// Soft confirmation + selection click when gaze is verified off-screen
    public func gazeVerified() {
        guard isEnabled else { return }
        softImpact.impactOccurred(intensity: 0.7)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            self?.selectionFeedback.selectionChanged()
        }
    }
    
    public enum NudgeLevel {
        case gentle
        case firm
        case insistent
    }
    
    /// Escalating haptic pattern when user looks back at screen
    public func nudge(_ level: NudgeLevel) {
        guard isEnabled else { return }
        switch level {
        case .gentle:
            rigidImpact.impactOccurred(intensity: 0.9)
        case .firm:
            rigidImpact.impactOccurred(intensity: 1.0)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
                self?.rigidImpact.impactOccurred(intensity: 1.0)
            }
        case .insistent:
            heavyImpact.impactOccurred(intensity: 1.0)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
                self?.heavyImpact.impactOccurred(intensity: 1.0)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
                    self?.heavyImpact.impactOccurred(intensity: 1.0)
                }
            }
        }
    }
    
    /// Celebration sequence upon completing 20-second break
    public func celebration() {
        guard isEnabled else { return }
        notificationFeedback.notificationOccurred(.success)
        
        // Triple tick for score badge presentation (+2 score)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
            self?.playScoreTickSequence()
        }
    }
    
    private func playScoreTickSequence() {
        selectionFeedback.selectionChanged()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
            self?.selectionFeedback.selectionChanged()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
                self?.selectionFeedback.selectionChanged()
            }
        }
    }
    
    /// Subtle tick when tapping skip
    public func skipped() {
        guard isEnabled else { return }
        lightImpact.impactOccurred(intensity: 0.5)
    }
}
