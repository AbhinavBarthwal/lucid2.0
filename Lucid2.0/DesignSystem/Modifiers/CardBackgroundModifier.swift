//
//  CardBackgroundModifier.swift
//  Lucid2.0
//
//  Created by Antigravity on 20/09/26.
//

import SwiftUI

public struct CardBackgroundModifier: ViewModifier {
    public let top: Color
    public let bottom: Color
    public let corner: CGFloat

    public init(top: Color, bottom: Color, corner: CGFloat = 32) {
        self.top = top
        self.bottom = bottom
        self.corner = corner
    }

    public func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: corner, style: .continuous)
        content
            .background(
                shape.fill(LinearGradient(colors: [top.opacity(0.62), bottom.opacity(0.78)],
                                          startPoint: .topLeading,
                                          endPoint: .bottomTrailing))
            )
            .glassEffect(.regular.tint(top.opacity(0.30)), in: shape)
            .overlay(
                // Specular highlight along the top edge
                shape
                    .fill(LinearGradient(colors: [Color.white.opacity(0.10), .clear],
                                         startPoint: .top, endPoint: .init(x: 0.5, y: 0.35)))
                    .allowsHitTesting(false)
            )
            .overlay(
                shape.strokeBorder(
                    LinearGradient(colors: [Color.white.opacity(0.30), Color.white.opacity(0.04), Color.white.opacity(0.12)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: 1
                )
            )
    }
}

public extension View {
    func cardBackground(top: Color, bottom: Color, corner: CGFloat = 32) -> some View {
        self.modifier(CardBackgroundModifier(top: top, bottom: bottom, corner: corner))
    }
}
