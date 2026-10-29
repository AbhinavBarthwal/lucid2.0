//
//  HomeHeaderBar.swift
//  Lucid2.0
//
//  Created by Antigravity on 20/09/26.
//

import SwiftUI

public struct HomeHeaderBar: View {
    public var streakCount: Int = 0
    public var onProfileTapped: (() -> Void)? = nil

    public init(streakCount: Int = 0, onProfileTapped: (() -> Void)? = nil) {
        self.streakCount = streakCount
        self.onProfileTapped = onProfileTapped
    }

    public var body: some View {
        HStack(spacing: 0) {
            Text("Lucid")
                .font(.system(.largeTitle, design: .rounded).weight(.semibold))
                .foregroundStyle(.white)

            Spacer()

            HStack(spacing: 6) {
                Image(systemName: "drop.fill")
                    .font(.title2)
                    .foregroundStyle(Palette.warmGradient)
                Text("\(streakCount)")
                    .font(.system(.title2, design: .rounded).weight(.medium))
                    .foregroundStyle(Color.white.opacity(0.5))
            }
            .padding(.trailing, 22)

            Button {
                onProfileTapped?()
            } label: {
                ZStack {
                    RoundedPolygon(sides: 6, cornerRadius: 8)
                        .fill(Palette.amber.opacity(0.07))
                    RoundedPolygon(sides: 6, cornerRadius: 8)
                        .stroke(Palette.amber.opacity(0.75), lineWidth: 1.5)
                    Image(systemName: "person.fill")
                        .font(.headline)
                        .foregroundStyle(Palette.warmGradient)
                }
                .frame(width: 38, height: 38)
            }
            .buttonStyle(.plain)
        }
        .padding(.leading, 20)
        .padding(.trailing, 30)
        .frame(minHeight: 48)
    }
}
