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
                .font(.system(size: 34, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)

            Spacer()

            HStack(spacing: 6) {
                Image(systemName: "drop.fill")
                    .font(.system(size: 25))
                    .foregroundStyle(Palette.warmGradient)
                Text("\(streakCount)")
                    .font(.system(size: 24, weight: .medium, design: .rounded))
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
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(Palette.warmGradient)
                }
                .frame(width: 38, height: 38)
            }
            .buttonStyle(.plain)
        }
        .padding(.leading, 20)
        .padding(.trailing, 30)
        .frame(height: 48)
    }
}
