//
//  MandalaColorEngine.swift
//  Lucid2.0
//
//  Created by Antigravity on 14/10/26.
//

import SwiftUI

/// High-performance HSB color interpolation engine for the 20-20-20 Mandala animation.
/// Computes continuous spectral hue shifts with per-layer offsets, generating kaleidoscopic depth.
public struct MandalaColorEngine: Sendable {
    
    // MARK: - Color Stop Definition
    public struct HSBStop: Sendable {
        public let position: Double   // 0.0 ... 1.0 within breath cycle
        public let hue: Double        // 0.0 ... 1.0 (degrees / 360)
        public let saturation: Double // 0.0 ... 1.0
        public let brightness: Double // 0.0 ... 1.0
        
        public init(position: Double, hueDegrees: Double, saturation: Double, brightness: Double) {
            self.position = position
            self.hue = hueDegrees / 360.0
            self.saturation = saturation
            self.brightness = brightness
        }
    }
    
    // MARK: - 6-Phase Breathing Journey Color Stops
    public static let stops: [HSBStop] = [
        HSBStop(position: 0.00, hueDegrees: 260.0, saturation: 0.65, brightness: 0.63), // 1. Deep Indigo (Inhale Start)
        HSBStop(position: 0.20, hueDegrees: 195.0, saturation: 0.85, brightness: 0.93), // 2. Bright Cyan (Expanding)
        HSBStop(position: 0.40, hueDegrees: 155.0, saturation: 0.75, brightness: 0.83), // 3. Vivid Teal (Peak Inhale)
        HSBStop(position: 0.55, hueDegrees: 40.0,  saturation: 0.80, brightness: 1.00), // 4. Warm Amber (Transition / Lucid brand)
        HSBStop(position: 0.75, hueDegrees: 20.0,  saturation: 0.99, brightness: 0.99), // 5. Hot Ember (Exhale Release)
        HSBStop(position: 0.90, hueDegrees: 50.0,  saturation: 0.45, brightness: 1.00), // 6. Soft Honey (Settling Trough)
        HSBStop(position: 1.00, hueDegrees: 260.0, saturation: 0.65, brightness: 0.63)  // Loop return to Deep Indigo
    ]
    
    // MARK: - Layer Phase Offsets
    public enum LayerOffset {
        public static let glowAura: Double = 0.0
        public static let outerRing: Double = 0.0
        public static let outerPetals: Double = 0.10
        public static let middleRing: Double = 0.15
        public static let middlePetals: Double = 0.25
        public static let innerRing: Double = 0.30
        public static let innerPetals: Double = 0.40
        public static let centerJewel: Double = 0.50 // Exact opposite complementary hue
        public static let radiatingLines: Double = 0.0
    }
    
    // MARK: - Color Interpolation
    
    /// Returns the interpolated SwiftUI Color for a given breathing progress and layer phase offset.
    /// - Parameters:
    ///   - progress: Breathing progress from 0.0 to 1.0.
    ///   - layerOffset: Time offset applied to this layer (0.0 to 1.0).
    ///   - tintOverride: Optional override color (e.g. Amber in nudge mode).
    ///   - tintProgress: 0.0 = full natural breath color, 1.0 = full tintOverride.
    public static func color(
        at progress: Double,
        layerOffset: Double = 0.0,
        tintOverride: Color? = nil,
        tintProgress: Double = 0.0
    ) -> Color {
        // Wrap shifted time into [0.0, 1.0)
        var t = (progress + layerOffset).truncatingRemainder(dividingBy: 1.0)
        if t < 0.0 { t += 1.0 }
        
        let naturalColor = evaluateHSB(at: t)
        
        guard let tint = tintOverride, tintProgress > 0.0 else {
            return naturalColor
        }
        
        if tintProgress >= 1.0 {
            return tint
        }
        
        // Return natural color when tint progress is minimal
        return naturalColor
    }
    
    /// Evaluates the natural breathing color at normalized time t in [0.0, 1.0].
    private static func evaluateHSB(at t: Double) -> Color {
        // Find segment
        var lower = stops[0]
        var upper = stops[1]
        
        for i in 0..<(stops.count - 1) {
            if t >= stops[i].position && t <= stops[i + 1].position {
                lower = stops[i]
                upper = stops[i + 1]
                break
            }
        }
        
        let range = upper.position - lower.position
        let fraction = range > 0.00001 ? (t - lower.position) / range : 0.0
        
        // Interpolate hue along the shortest circular path
        var h1 = lower.hue
        var h2 = upper.hue
        var diff = h2 - h1
        if diff > 0.5 {
            diff -= 1.0
        } else if diff < -0.5 {
            diff += 1.0
        }
        var interpolatedHue = (h1 + diff * fraction).truncatingRemainder(dividingBy: 1.0)
        if interpolatedHue < 0 { interpolatedHue += 1.0 }
        
        let interpolatedSat = lower.saturation + (upper.saturation - lower.saturation) * fraction
        let interpolatedBri = lower.brightness + (upper.brightness - lower.brightness) * fraction
        
        return Color(hue: interpolatedHue, saturation: interpolatedSat, brightness: interpolatedBri)
    }
}
