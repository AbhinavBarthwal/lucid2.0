//
//  LibraryRow.swift
//  Lucid2.0
//
//  Compact, scannable row for an exercise or vision test in the Train library.
//

import SwiftUI

public struct LibraryRow: View {
    public let imageName: String
    public let title: String
    public let subtitle: String
    public let duration: String
    public var badge: String? = nil
    public var needsCamera: Bool = false
    public let onTap: () -> Void

    public init(
        imageName: String,
        title: String,
        subtitle: String,
        duration: String,
        badge: String? = nil,
        needsCamera: Bool = false,
        onTap: @escaping () -> Void
    ) {
        self.imageName = imageName
        self.title = title
        self.subtitle = subtitle
        self.duration = duration
        self.badge = badge
        self.needsCamera = needsCamera
        self.onTap = onTap
    }

    public var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                Image(imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 88, height: 88)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.12), lineWidth: 0.5)
                    )

                VStack(alignment: .leading, spacing: 5) {
                    HStack(spacing: 6) {
                        Text(title)
                            .font(.headline)
                            .foregroundStyle(.white)
                            .lineLimit(1)
                    }
                    Text(subtitle)
                        .font(.footnote)
                        .foregroundStyle(Color.white.opacity(0.65))
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                    HStack(spacing: 8) {
                        Label(duration, systemImage: "clock")
                        if needsCamera {
                            Label("Camera", systemImage: "camera.fill")
                        }
                        if let badge {
                            Text(badge)
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(Palette.amber)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 2)
                                .background(Capsule().fill(Palette.amber.opacity(0.15)))
                        }
                    }
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Color.white.opacity(0.5))
                    .labelStyle(.titleAndIcon)
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.white.opacity(0.35))
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color.white.opacity(0.05))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
            )
            .contentShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        VStack(spacing: 10) {
            LibraryRow(imageName: ExerciseDefinition.blinkTraining.imageName,
                       title: "Blink Training",
                       subtitle: "Restore a natural blink rate",
                       duration: "2 mins", badge: "For you", needsCamera: true, onTap: {})
            LibraryRow(imageName: ExerciseDefinition.neckMobility.imageName,
                       title: "Neck Mobility",
                       subtitle: "Release tension from screen posture",
                       duration: "2 mins", onTap: {})
        }
        .padding()
    }
}
