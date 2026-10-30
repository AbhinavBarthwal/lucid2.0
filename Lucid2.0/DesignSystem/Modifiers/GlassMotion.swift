//
//  GlassMotion.swift
//  Lucid2.0
//
//  Shared glass + motion building blocks:
//  - AmbientGlowBackground: slow drifting colour so glass has something to refract
//  - PressEffectStyle: per-button, press-only animation + haptic (inspired by HoldToCommitButton)
//  - staggeredEntrance: cards rise, unblur and settle in sequence
//  All motion respects Reduce Motion.
//

import SwiftUI

// MARK: - Ambient Glow Background

public struct AmbientGlowBackground: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init() {}

    public var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 24.0, paused: reduceMotion)) { timeline in
            let t = reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate
            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height
                ZStack {
                    orb(Palette.ember, size: w * 1.1, opacity: 0.26)
                        .position(x: w * (0.15 + 0.12 * sin(t / 7)), y: h * (0.45 + 0.08 * cos(t / 9)))
                    orb(Color(red: 0.20, green: 0.38, blue: 0.95), size: w * 1.2, opacity: 0.24)
                        .position(x: w * (0.9 + 0.10 * cos(t / 8)), y: h * (0.62 + 0.10 * sin(t / 6)))
                    orb(Color(red: 0.55, green: 0.25, blue: 0.85), size: w * 0.9, opacity: 0.18)
                        .position(x: w * (0.5 + 0.2 * sin(t / 10)), y: h * (0.85 + 0.06 * cos(t / 7)))
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func orb(_ color: Color, size: CGFloat, opacity: Double) -> some View {
        Circle()
            .fill(RadialGradient(colors: [color.opacity(opacity), .clear],
                                 center: .center, startRadius: 0, endRadius: size / 2))
            .frame(width: size, height: size)
    }
}

// MARK: - Shimmer Sweep

public struct ShimmerSweep: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    public var period: Double = 4.5

    public init(period: Double = 4.5) {
        self.period = period
    }

    public var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: reduceMotion)) { timeline in
            GeometryReader { geo in
                let t = timeline.date.timeIntervalSinceReferenceDate
                let phase = (t.truncatingRemainder(dividingBy: period)) / period
                // Sweep only during the first ~40% of each period, then rest
                let progress = min(1, phase / 0.4)
                let bandWidth = geo.size.width * 0.35
                Rectangle()
                    .fill(LinearGradient(colors: [.clear, Color.white.opacity(0.38), .clear],
                                         startPoint: .leading, endPoint: .trailing))
                    .frame(width: bandWidth)
                    .rotationEffect(.degrees(18))
                    .offset(x: -bandWidth + (geo.size.width + bandWidth * 2) * progress)
                    .blendMode(.plusLighter)
                    .opacity(reduceMotion ? 0 : 1)
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Press Effect Buttons

/// Each primary button gets its own press-only animation and haptic.
/// Nothing animates until the finger lands.
public enum PressEffect {
    /// Concentric rings spread from the touch point (Eye Tests).
    case ripple
    /// A bright band wipes across the button (Daily Exercise).
    case wipe
    /// A glow blooms outward from the centre (Today's session).
    case bloom

    fileprivate var duration: Double {
        switch self {
        case .ripple: return 0.8
        case .wipe:   return 0.55
        case .bloom:  return 0.7
        }
    }

    fileprivate var pressFeedback: SensoryFeedback {
        switch self {
        case .ripple: return .impact(flexibility: .soft, intensity: 0.9)
        case .wipe:   return .impact(weight: .heavy, intensity: 0.8)
        case .bloom:  return .start
        }
    }
}

public struct PressEffectStyle: ButtonStyle {
    public let effect: PressEffect

    public init(_ effect: PressEffect) {
        self.effect = effect
    }

    public func makeBody(configuration: Configuration) -> some View {
        PressEffectBody(configuration: configuration, effect: effect)
    }
}

private struct PressEffectBody: View {
    let configuration: ButtonStyleConfiguration
    let effect: PressEffect

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var touch: CGPoint? = nil
    @State private var progress: CGFloat = 0
    @State private var fade: Double = 0
    @State private var touchLocked = false

    var body: some View {
        configuration.label
            .overlay {
                GeometryReader { geo in
                    effectLayer(size: geo.size)
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipShape(Capsule())
                        .contentShape(Capsule())
                        .simultaneousGesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { value in
                                    guard !touchLocked else { return }
                                    touchLocked = true
                                    touch = value.location
                                    progress = 0
                                    fade = reduceMotion ? 0 : 1
                                    withAnimation(.easeOut(duration: effect.duration)) { progress = 1 }
                                }
                                .onEnded { _ in
                                    touchLocked = false
                                    withAnimation(.easeOut(duration: 0.35)) { fade = 0 }
                                }
                        )
                }
                .allowsHitTesting(false)
            }
            .scaleEffect(configuration.isPressed ? 0.965 : 1)
            .animation(.spring(response: 0.28, dampingFraction: 0.7), value: configuration.isPressed)
            .sensoryFeedback(trigger: configuration.isPressed) { _, pressed in
                pressed ? effect.pressFeedback : .impact(weight: .light)
            }
    }

    @ViewBuilder
    private func effectLayer(size: CGSize) -> some View {
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        let origin = touch ?? center
        let reach = hypot(max(origin.x, size.width - origin.x), max(origin.y, size.height - origin.y)) * 1.15

        switch effect {
        case .ripple:
            ZStack {
                ForEach(0..<3, id: \.self) { i in
                    let p = min(1, max(0, progress * 1.25 - CGFloat(i) * 0.18))
                    Circle()
                        .stroke(Color.white.opacity(Double(1 - p) * 0.75 * fade), lineWidth: 2.5 - CGFloat(i) * 0.5)
                        .frame(width: reach * 2 * p, height: reach * 2 * p)
                        .position(origin)
                }
            }
            .blendMode(.plusLighter)

        case .wipe:
            let band = size.width * 0.45
            Rectangle()
                .fill(LinearGradient(colors: [.clear, Color.white.opacity(0.7), .clear],
                                     startPoint: .leading, endPoint: .trailing))
                .frame(width: band, height: size.height * 2)
                .rotationEffect(.degrees(20))
                .position(x: -band + (size.width + band * 2) * progress, y: size.height / 2)
                .opacity(fade)
                .blendMode(.plusLighter)

        case .bloom:
            Circle()
                .fill(RadialGradient(colors: [Palette.honey.opacity(0.95), Palette.amber.opacity(0.4), .clear],
                                     center: .center, startRadius: 0, endRadius: max(1, reach * progress)))
                .frame(width: reach * 2 * progress, height: reach * 2 * progress)
                .position(center)
                .opacity(Double(1 - progress * 0.55) * fade)
                .blendMode(.plusLighter)
        }
    }
}

// MARK: - Staggered Entrance

private struct StaggeredEntrance: ViewModifier {
    let index: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false

    func body(content: Content) -> some View {
        content
            .opacity(shown ? 1 : 0)
            .offset(y: shown ? 0 : 28)
            .scaleEffect(shown ? 1 : 0.97)
            .blur(radius: shown ? 0 : 6)
            .onAppear {
                guard !shown else { return }
                if reduceMotion {
                    shown = true
                } else {
                    withAnimation(.spring(response: 0.6, dampingFraction: 0.82).delay(Double(index) * 0.07)) {
                        shown = true
                    }
                }
            }
    }
}

public extension View {
    /// Rises, unblurs and settles into place once, delayed by `index` for a cascade.
    func staggeredEntrance(index: Int) -> some View {
        modifier(StaggeredEntrance(index: index))
    }
}
