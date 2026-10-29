//
//  MandalaView.swift
//  Lucid2.0
//
//  Created by Antigravity on 14/10/26.
//

import SwiftUI

/// Pure SwiftUI Canvas renderer for the Sacred Geometry 20-20-20 Mandala.
/// Executes at 60fps with zero layout overhead, rendering 8 concentric sacred geometric layers.
public struct MandalaView: View {
    @Bindable public var engine: MandalaAnimationEngine
    
    public init(engine: MandalaAnimationEngine) {
        self.engine = engine
    }
    
    public var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { timeline in
            Canvas { context, size in
                let center = CGPoint(x: size.width / 2.0, y: size.height / 2.0)
                let baseRadius = min(size.width, size.height) * 0.44
                let scale = engine.combinedScale
                let progress = engine.breathProgress
                
                // ── LAYER 0: Glow Aura ──
                drawGlowAura(context: context, center: center, radius: baseRadius * scale)
                
                // ── LAYER 1: 24 Radiating Geometric Lines ──
                if engine.showRadiatingLines {
                    drawRadiatingLines(
                        context: context,
                        center: center,
                        radius: baseRadius * scale,
                        progress: progress,
                        rotation: engine.layerRotations[4]
                    )
                }
                
                // ── LAYER 2: Outer Ring (48 Circles) ──
                drawOuterRing(
                    context: context,
                    center: center,
                    radius: baseRadius * scale * 0.90,
                    progress: progress,
                    rotation: engine.layerRotations[0]
                )
                
                // ── LAYER 3: Middle Ring (32 Teardrops) ──
                if engine.showMiddleRing {
                    drawMiddleRing(
                        context: context,
                        center: center,
                        radius: baseRadius * scale * 0.76,
                        progress: progress,
                        rotation: engine.layerRotations[1]
                    )
                }
                
                // ── LAYER 4: Inner Ring (16 Diamonds) ──
                if engine.showInnerRing {
                    drawInnerRing(
                        context: context,
                        center: center,
                        radius: baseRadius * scale * 0.62,
                        progress: progress,
                        rotation: engine.layerRotations[2]
                    )
                }
                
                // ── LAYERS 5, 6, 7: 3 Nested Petal Layers (8 Petals Each) ──
                drawPetalLayers(
                    context: context,
                    center: center,
                    baseRadius: baseRadius * scale,
                    progress: progress,
                    rotation: engine.layerRotations[3],
                    aperture: engine.petalApertureAngle.radians
                )
                
                // ── LAYER 8: Radiant Center Jewel ──
                drawCenterJewel(
                    context: context,
                    center: center,
                    radius: baseRadius * scale * 0.12,
                    progress: progress
                )
                
                // ── CELEBRATION / SPARKLE ORBITS ──
                if engine.showOrbitingParticles {
                    drawParticles(context: context, center: center)
                }
            }
            .onChange(of: timeline.date) { _, _ in
                engine.update(deltaTime: 1.0 / 60.0)
            }
        }
    }
    
    // MARK: - Layer 0: Glow Aura
    private func drawGlowAura(context: GraphicsContext, center: CGPoint, radius: Double) {
        let auraRadius = radius * 1.35
        let glow = engine.glowColor.opacity(engine.glowOpacity)
        
        let auraRect = CGRect(
            x: center.x - auraRadius,
            y: center.y - auraRadius,
            width: auraRadius * 2.0,
            height: auraRadius * 2.0
        )
        
        var path = Path()
        path.addEllipse(in: auraRect)
        
        context.fill(
            path,
            with: .radialGradient(
                Gradient(colors: [glow, glow.opacity(0.3), .clear]),
                center: center,
                startRadius: 0,
                endRadius: auraRadius
            )
        )
    }
    
    // MARK: - Layer 1: Radiating Lines (24 rays)
    private func drawRadiatingLines(
        context: GraphicsContext,
        center: CGPoint,
        radius: Double,
        progress: Double,
        rotation: Double
    ) {
        let lineColor = MandalaColorEngine.color(
            at: progress,
            layerOffset: MandalaColorEngine.LayerOffset.radiatingLines,
            tintOverride: engine.stateColorOverride,
            tintProgress: engine.colorTransitionProgress
        ).opacity(0.18)
        
        for i in 0..<24 {
            let angle = Double(i) * (.pi * 2.0 / 24.0) + rotation
            let pInner = pointOnCircle(center: center, radius: radius * 0.28, angle: angle)
            let pOuter = pointOnCircle(center: center, radius: radius * 1.08, angle: angle)
            
            var line = Path()
            line.move(to: pInner)
            line.addLine(to: pOuter)
            context.stroke(line, with: .color(lineColor), lineWidth: 0.75)
        }
    }
    
    // MARK: - Layer 2: Outer Ring (48 Circles)
    private func drawOuterRing(
        context: GraphicsContext,
        center: CGPoint,
        radius: Double,
        progress: Double,
        rotation: Double
    ) {
        let dotColor = MandalaColorEngine.color(
            at: progress,
            layerOffset: MandalaColorEngine.LayerOffset.outerRing,
            tintOverride: engine.stateColorOverride,
            tintProgress: engine.colorTransitionProgress
        )
        let dotRadius = radius * 0.024
        
        // Draw thin track ring
        var track = Path()
        track.addEllipse(in: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
        context.stroke(track, with: .color(dotColor.opacity(0.25)), lineWidth: 0.6)
        
        for i in 0..<48 {
            let angle = Double(i) * (.pi * 2.0 / 48.0) + rotation
            let pos = pointOnCircle(center: center, radius: radius, angle: angle)
            
            var circle = Path()
            circle.addEllipse(in: CGRect(
                x: pos.x - dotRadius,
                y: pos.y - dotRadius,
                width: dotRadius * 2.0,
                height: dotRadius * 2.0
            ))
            context.fill(circle, with: .color(dotColor))
        }
    }
    
    // MARK: - Layer 3: Middle Ring (32 Teardrops)
    private func drawMiddleRing(
        context: GraphicsContext,
        center: CGPoint,
        radius: Double,
        progress: Double,
        rotation: Double
    ) {
        let shapeColor = MandalaColorEngine.color(
            at: progress,
            layerOffset: MandalaColorEngine.LayerOffset.middleRing,
            tintOverride: engine.stateColorOverride,
            tintProgress: engine.colorTransitionProgress
        )
        
        for i in 0..<32 {
            let angle = Double(i) * (.pi * 2.0 / 32.0) + rotation
            drawTeardrop(
                context: context,
                center: center,
                distance: radius,
                angle: angle,
                size: radius * 0.055,
                color: shapeColor
            )
        }
    }
    
    // MARK: - Layer 4: Inner Ring (16 Diamonds)
    private func drawInnerRing(
        context: GraphicsContext,
        center: CGPoint,
        radius: Double,
        progress: Double,
        rotation: Double
    ) {
        let diamondColor = MandalaColorEngine.color(
            at: progress,
            layerOffset: MandalaColorEngine.LayerOffset.innerRing,
            tintOverride: engine.stateColorOverride,
            tintProgress: engine.colorTransitionProgress
        )
        
        for i in 0..<16 {
            let angle = Double(i) * (.pi * 2.0 / 16.0) + rotation
            drawDiamond(
                context: context,
                center: center,
                distance: radius,
                angle: angle,
                size: radius * 0.065,
                color: diamondColor
            )
        }
    }
    
    // MARK: - Layers 5-7: 3 Nested Petal Layers (8 Petals Each)
    private func drawPetalLayers(
        context: GraphicsContext,
        center: CGPoint,
        baseRadius: Double,
        progress: Double,
        rotation: Double,
        aperture: Double
    ) {
        let layerRadii: [Double] = [0.68, 0.48, 0.30]
        let layerOffsets: [Double] = [
            MandalaColorEngine.LayerOffset.outerPetals,
            MandalaColorEngine.LayerOffset.middlePetals,
            MandalaColorEngine.LayerOffset.innerPetals
        ]
        let opacities: [Double] = [0.45, 0.65, 0.85]
        
        for layer in 0..<3 {
            let currentRadius = baseRadius * layerRadii[layer]
            let petalColor = MandalaColorEngine.color(
                at: progress,
                layerOffset: layerOffsets[layer],
                tintOverride: engine.stateColorOverride,
                tintProgress: engine.colorTransitionProgress
            ).opacity(opacities[layer])
            
            // Stagger rotation per layer for natural flower depth
            let layerRotation = rotation + Double(layer) * (.pi / 8.0)
            
            for i in 0..<8 {
                let baseAngle = Double(i) * (.pi * 2.0 / 8.0) + layerRotation
                drawPetal(
                    context: context,
                    center: center,
                    radius: currentRadius,
                    angle: baseAngle,
                    aperture: aperture,
                    color: petalColor
                )
            }
        }
    }
    
    // MARK: - Layer 8: Radiant Center Jewel
    private func drawCenterJewel(
        context: GraphicsContext,
        center: CGPoint,
        radius: Double,
        progress: Double
    ) {
        let jewelColor = MandalaColorEngine.color(
            at: progress,
            layerOffset: MandalaColorEngine.LayerOffset.centerJewel,
            tintOverride: engine.stateColorOverride,
            tintProgress: engine.colorTransitionProgress
        )
        
        let rect = CGRect(
            x: center.x - radius,
            y: center.y - radius,
            width: radius * 2.0,
            height: radius * 2.0
        )
        
        var jewelPath = Path()
        jewelPath.addEllipse(in: rect)
        
        // Brilliant glowing radial core with crisp white pinpoint center
        context.fill(
            jewelPath,
            with: .radialGradient(
                Gradient(colors: [.white, jewelColor, jewelColor.opacity(0.1)]),
                center: center,
                startRadius: 0,
                endRadius: radius
            )
        )
        
        // Surrounding delicate ring
        var innerRingPath = Path()
        let ringRadius = radius * 1.25
        innerRingPath.addEllipse(in: CGRect(
            x: center.x - ringRadius,
            y: center.y - ringRadius,
            width: ringRadius * 2.0,
            height: ringRadius * 2.0
        ))
        context.stroke(innerRingPath, with: .color(jewelColor.opacity(0.6)), lineWidth: 1.0)
    }
    
    // MARK: - Celebration / Sparkle Orbit Particles
    private func drawParticles(context: GraphicsContext, center: CGPoint) {
        for p in engine.particles {
            let pos = pointOnCircle(center: center, radius: p.radius * engine.combinedScale, angle: p.angle)
            let particleColor = Palette.amber.opacity(p.opacity)
            
            var dot = Path()
            dot.addEllipse(in: CGRect(
                x: pos.x - p.size / 2.0,
                y: pos.y - p.size / 2.0,
                width: p.size,
                height: p.size
            ))
            context.fill(dot, with: .color(particleColor))
        }
    }
    
    // MARK: - Geometric Path Generators
    
    private func drawPetal(
        context: GraphicsContext,
        center: CGPoint,
        radius: Double,
        angle: Double,
        aperture: Double,
        color: Color
    ) {
        let tip = pointOnCircle(center: center, radius: radius, angle: angle)
        let leftCtrl = pointOnCircle(center: center, radius: radius * 0.65, angle: angle - aperture)
        let rightCtrl = pointOnCircle(center: center, radius: radius * 0.65, angle: angle + aperture)
        let origin = pointOnCircle(center: center, radius: radius * 0.15, angle: angle)
        
        var path = Path()
        path.move(to: origin)
        path.addQuadCurve(to: tip, control: leftCtrl)
        path.addQuadCurve(to: origin, control: rightCtrl)
        path.closeSubpath()
        
        context.fill(path, with: .color(color))
        context.stroke(path, with: .color(.white.opacity(0.2)), lineWidth: 0.5)
    }
    
    private func drawDiamond(
        context: GraphicsContext,
        center: CGPoint,
        distance: Double,
        angle: Double,
        size: Double,
        color: Color
    ) {
        let c = pointOnCircle(center: center, radius: distance, angle: angle)
        let half = size / 2.0
        
        var path = Path()
        path.move(to: CGPoint(x: c.x, y: c.y - half))
        path.addLine(to: CGPoint(x: c.x + half * 0.7, y: c.y))
        path.addLine(to: CGPoint(x: c.x, y: c.y + half))
        path.addLine(to: CGPoint(x: c.x - half * 0.7, y: c.y))
        path.closeSubpath()
        
        context.fill(path, with: .color(color))
    }
    
    private func drawTeardrop(
        context: GraphicsContext,
        center: CGPoint,
        distance: Double,
        angle: Double,
        size: Double,
        color: Color
    ) {
        let c = pointOnCircle(center: center, radius: distance, angle: angle)
        let radius = size / 2.0
        
        var path = Path()
        path.addEllipse(in: CGRect(x: c.x - radius, y: c.y - radius, width: radius * 2.0, height: radius * 2.0))
        context.fill(path, with: .color(color))
    }
    
    private func pointOnCircle(center: CGPoint, radius: Double, angle: Double) -> CGPoint {
        CGPoint(
            x: center.x + CGFloat(cos(angle) * radius),
            y: center.y + CGFloat(sin(angle) * radius)
        )
    }
}

// MARK: - Previews
#Preview("Mandala Interactive Canvas") {
    struct InteractiveMandalaPreview: View {
        @State private var engine = MandalaAnimationEngine()
        
        var body: some View {
            ZStack {
                Color.black.ignoresSafeArea()
                
                VStack(spacing: 24) {
                    Text("Mandala Sacred Geometry")
                        .font(.system(.title3, design: .rounded).weight(.bold))
                        .foregroundStyle(.white)
                        .padding(.top, 20)
                    
                    MandalaView(engine: engine)
                        .frame(width: 320, height: 320)
                    
                    // State switcher buttons for interactive testing
                    HStack(spacing: 8) {
                        Button("Breathing") {
                            engine.transitionTo(.breathing)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(Palette.amber)
                        
                        Button("Verified") {
                            engine.transitionTo(.verified)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.brandMint)
                        
                        Button("Nudge") {
                            engine.transitionTo(.nudge(count: 1))
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(Palette.ember)
                        
                        Button("Bloom") {
                            engine.transitionTo(.blooming)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(Palette.honey)
                    }
                    .font(.caption.weight(.semibold))
                    
                    Text("Breath Progress: \(Int(engine.breathProgress * 100))%")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.6))
                }
            }
            .preferredColorScheme(.dark)
        }
    }
    
    return InteractiveMandalaPreview()
}
