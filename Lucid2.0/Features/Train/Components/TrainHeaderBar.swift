//
//  TrainHeaderBar.swift
//  Lucid2.0
//
//

import SwiftUI

public struct TrainHeaderBar: View {
    public var onProfileTapped: (() -> Void)? = nil

    public init(onProfileTapped: (() -> Void)? = nil) {
        self.onProfileTapped = onProfileTapped
    }

    public var body: some View {
        HStack(spacing: 0) {
            Text("Train")
                .font(.system(.largeTitle, design: .rounded).weight(.semibold))
                .foregroundStyle(.white)

            Spacer()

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
