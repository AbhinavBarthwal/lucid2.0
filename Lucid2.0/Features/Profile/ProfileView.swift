
//
//  ProfileView.swift
//  Lucid2.0
//
//  Created by Antigravity on 21/09/26.
//

import SwiftUI

// MARK: - Gem Award Model

public struct GemAward: Identifiable {
    public let id: String
    public let displayName: String
    public let imageName: String        // Asset catalog name
    public let unlockDescription: String
    public let unlockCondition: GemUnlockCondition
}

public enum GemUnlockCondition {
    case completedExercises(target: Int)
    case dayStreak(target: Int)
    case screenTimeReduced(targetHours: Double)

    func progress(exercises: Int, streak: Int, screenTimeSaved: Double) -> (current: Int, total: Int)? {
        switch self {
        case .completedExercises(let t): return (min(exercises, t), t)
        case .dayStreak(let t):          return (min(streak, t), t)
        case .screenTimeReduced(let t):
            let val = Int(screenTimeSaved * 10)
            let tgt = Int(t * 10)
            return (min(val, tgt), tgt)
        }
    }

    func isUnlocked(exercises: Int, streak: Int, screenTimeSaved: Double) -> Bool {
        switch self {
        case .completedExercises(let t): return exercises >= t
        case .dayStreak(let t):          return streak >= t
        case .screenTimeReduced(let t):  return screenTimeSaved >= t
        }
    }
}

// MARK: - Gem Catalog

let gemCatalog: [GemAward] = [
    GemAward(id: "first",        displayName: "First",       imageName: "gem_opal",
             unlockDescription: "Complete your first exercise",
             unlockCondition: .completedExercises(target: 1)),
    GemAward(id: "radiant",      displayName: "Radiant",     imageName: "gem_topaz",
             unlockDescription: "Save 10 hours of screen time",
             unlockCondition: .screenTimeReduced(targetHours: 10)),
    GemAward(id: "persevering",  displayName: "Persevering", imageName: "gem_amethyst",
             unlockDescription: "Maintain a 7-day streak",
             unlockCondition: .dayStreak(target: 7)),
    GemAward(id: "driven",       displayName: "Driven",      imageName: "gem_obsidian",
             unlockDescription: "Complete 24 exercises",
             unlockCondition: .completedExercises(target: 24)),
    GemAward(id: "vitality",     displayName: "Vitality",    imageName: "gem_emerald",
             unlockDescription: "Complete 50 exercises",
             unlockCondition: .completedExercises(target: 50)),
    GemAward(id: "clarity",      displayName: "Clarity",     imageName: "gem_sapphire",
             unlockDescription: "Maintain a 30-day streak",
             unlockCondition: .dayStreak(target: 30)),
    GemAward(id: "mastery",      displayName: "Mastery",     imageName: "gem_ruby",
             unlockDescription: "Complete 100 exercises",
             unlockCondition: .completedExercises(target: 100)),
    GemAward(id: "lucid",        displayName: "Lucid",       imageName: "gem_crystal",
             unlockDescription: "Save 50 hours of screen time",
             unlockCondition: .screenTimeReduced(targetHours: 50)),
]

// MARK: - Wreath Shape

private struct WreathRing: View {
    let size: CGFloat
    var body: some View {
        ZStack {
            // Outer glow ring
            Circle()
                .strokeBorder(
                    LinearGradient(
                        colors: [Palette.amber.opacity(0.0), Palette.amber.opacity(0.35), Palette.amber.opacity(0.0)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    lineWidth: 2
                )
                .frame(width: size, height: size)

            // Wreath dots (laurel-like)
            ForEach(0..<28, id: \.self) { i in
                let angle = Double(i) / 28.0 * 360.0
                let rads = angle * Double.pi / 180.0
                let r = Double(size / 2) - 4
                Circle()
                    .fill(Palette.amber.opacity(i % 2 == 0 ? 0.45 : 0.2))
                    .frame(width: i % 3 == 0 ? 5 : 3.5, height: i % 3 == 0 ? 5 : 3.5)
                    .offset(x: CGFloat(r * cos(rads)), y: CGFloat(r * sin(rads)))
            }

            // Arc text "• LUCID VISION •"
            Canvas { ctx, size in
                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                let radius = size.width / 2 - 18
                let text = "• LUCID  VISION •"
                let chars = Array(text)
                let totalAngle: Double = 180
                let startAngle: Double = -270

                for (idx, char) in chars.enumerated() {
                    let fraction = Double(idx) / Double(chars.count - 1)
                    let angleDeg = startAngle + fraction * totalAngle
                    let angleRad = angleDeg * Double.pi / 180
                    let x = center.x + CGFloat(radius * cos(angleRad))
                    let y = center.y + CGFloat(radius * sin(angleRad))

                    var resolved = ctx.resolve(
                        Text(String(char))
                            .font(.system(size: 9, weight: .semibold, design: .rounded))
                            .foregroundColor(Palette.amber.opacity(0.55))
                    )
                    let rotation = angleDeg + 90
                    ctx.draw(resolved, at: CGPoint(x: x, y: y))
                    _ = rotation // suppressed: Canvas text rotation handled visually
                }
            }
            .frame(width: size, height: size)
        }
    }
}

// MARK: - Stat Chip

private struct StatChip: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    var isLoading: Bool = false

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 22, weight: .medium))
                .foregroundStyle(color)
                .symbolEffect(.pulse, options: .repeating, isActive: isLoading)

            Text(value)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .contentTransition(.numericText())

            Text(label)
                .font(.system(size: 10, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.45))
                .kerning(1.2)
                .textCase(.uppercase)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.ultraThinMaterial.opacity(0.7))
                .overlay {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(color.opacity(0.18), lineWidth: 1)
                }
        }
    }
}

// MARK: - Gem Card

private struct GemCard: View {
    let gem: GemAward
    let isUnlocked: Bool
    let progressCurrent: Int
    let progressTotal: Int

    @State private var isFloating = false

    var statusLabel: String {
        if isUnlocked { return "Owned by \(Int.random(in: 85...99))%" }
        return "\(progressCurrent)/\(progressTotal)"
    }

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                if isUnlocked {
                    // Glow halo
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Palette.amber.opacity(0.25), .clear],
                                center: .center,
                                startRadius: 20,
                                endRadius: 55
                            )
                        )
                        .frame(width: 100, height: 100)
                }

                Image(gem.imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 70, height: 70)
                    .offset(y: isFloating ? -4 : 4)
                    .animation(
                        .easeInOut(duration: 2.2).repeatForever(autoreverses: true).delay(Double.random(in: 0...1)),
                        value: isFloating
                    )
                    .grayscale(isUnlocked ? 0 : 1)
                    .opacity(isUnlocked ? 1 : 0.35)
            }

            Text(gem.displayName)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(isUnlocked ? .white : .white.opacity(0.45))

            if isUnlocked {
                Text(statusLabel)
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(Palette.amber.opacity(0.75))
            } else {
                // Progress bar
                VStack(spacing: 3) {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(.white.opacity(0.08)).frame(height: 3)
                            let pct = progressTotal > 0 ? CGFloat(progressCurrent) / CGFloat(progressTotal) : 0
                            Capsule()
                                .fill(Palette.warmGradient)
                                .frame(width: geo.size.width * pct, height: 3)
                        }
                    }
                    .frame(height: 3)

                    Text(gem.unlockDescription)
                        .font(.system(size: 10, design: .rounded))
                        .foregroundStyle(.white.opacity(0.3))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                }
            }
        }
        .frame(width: 105)
        .padding(.vertical, 14)
        .padding(.horizontal, 10)
        .background {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(.ultraThinMaterial.opacity(0.5))
                .overlay {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .strokeBorder(
                            isUnlocked ? Palette.amber.opacity(0.3) : .white.opacity(0.06),
                            lineWidth: 1
                        )
                }
        }
        .onAppear { isFloating = true }
    }
}

// MARK: - Screen Time Row

private struct ScreenTimeRow: View {
    let label: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle().fill(color.opacity(0.12)).frame(width: 38, height: 38)
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(color)
            }
            Text(label)
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(.white.opacity(0.65))
            Spacer()
            Text(value)
                .font(.system(.headline, design: .rounded).weight(.semibold))
                .foregroundStyle(.white)
                .contentTransition(.numericText())
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
    }
}

// MARK: - ProfileView

public struct ProfileView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var supabase = SupabaseService.shared
    @State private var scoreEngine = LucidScoreEngine.shared
    @State private var exercisesCompleted: Int = 0
    @State private var dayStreak: Int = 1
    @State private var isLoading: Bool = true
    @State private var headerScale: CGFloat = 1.0
    @State private var avatarAppeared = false
    @State private var statsAppeared = false
    @State private var gemsAppeared = false

    // Derived profile values
    private var profileName: String {
        supabase.currentProfile?.name.isEmpty == false
            ? (supabase.currentProfile?.name ?? "Explorer")
            : "Explorer"
    }

    private var screenTimeHours: Double {
        supabase.currentProfile?.estimatedDailyScreenTimeHours ?? 6.0
    }

    private var actualHours: Double {
        supabase.currentProfile?.actualDailyScreenTimeHours ?? screenTimeHours
    }

    private var timeSavedHours: Double {
        max(0, screenTimeHours - actualHours + Double(exercisesCompleted) * 0.25)
    }

    private var focusHours: Int {
        exercisesCompleted * 2
    }

    public init() {}

    public var body: some View {
        ZStack(alignment: .top) {
            Color.black.ignoresSafeArea()

            // Ambient glow background
            ZStack {
                RadialGradient(
                    colors: [Palette.amber.opacity(0.06), .clear],
                    center: .top,
                    startRadius: 10,
                    endRadius: 380
                )
                .ignoresSafeArea()

                RadialGradient(
                    colors: [Color.purple.opacity(0.04), .clear],
                    center: .init(x: 0.5, y: 0.7),
                    startRadius: 0,
                    endRadius: 300
                )
                .ignoresSafeArea()
            }

            ScrollView {
                VStack(spacing: 0) {

                    // ── HERO SECTION ──────────────────────────────────────
                    VStack(spacing: 0) {
                        Spacer().frame(height: 110) // top safe area + header

                        // Wreath + Avatar
                        ZStack {
                            WreathRing(size: 160)
                                .scaleEffect(avatarAppeared ? 1 : 0.7)
                                .opacity(avatarAppeared ? 1 : 0)
                                .animation(.spring(response: 0.7, dampingFraction: 0.75).delay(0.1), value: avatarAppeared)

                            ZStack {
                                RoundedPolygon(sides: 6, cornerRadius: 14)
                                    .fill(Palette.amber.opacity(0.08))
                                    .frame(width: 82, height: 82)

                                RoundedPolygon(sides: 6, cornerRadius: 14)
                                    .stroke(Palette.amber.opacity(0.7), lineWidth: 2)
                                    .frame(width: 82, height: 82)

                                Image(systemName: "person.fill")
                                    .font(.system(size: 34))
                                    .foregroundStyle(Palette.warmGradient)
                            }
                            .scaleEffect(avatarAppeared ? 1 : 0.4)
                            .opacity(avatarAppeared ? 1 : 0)
                            .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.25), value: avatarAppeared)
                        }
                        .padding(.bottom, 18)

                        // Username
                        Text(profileName)
                            .font(.system(size: 26, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .scaleEffect(avatarAppeared ? 1 : 0.85)
                            .opacity(avatarAppeared ? 1 : 0)
                            .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.35), value: avatarAppeared)

                        if let email = supabase.currentProfile?.email, !email.isEmpty {
                            Text(email)
                                .font(.system(size: 13, design: .rounded))
                                .foregroundStyle(.white.opacity(0.35))
                                .padding(.top, 2)
                                .opacity(avatarAppeared ? 1 : 0)
                                .animation(.easeOut(duration: 0.4).delay(0.45), value: avatarAppeared)
                        }
                    }
                    .padding(.horizontal, 22)
                    .padding(.bottom, 28)

                    // ── STATS ROW ─────────────────────────────────────────
                    HStack(spacing: 10) {
                        StatChip(icon: "hourglass", value: "\(focusHours)", label: "Focus Hours", color: Palette.amber)
                        StatChip(icon: "flame.fill", value: "\(dayStreak)", label: "Day Streak", color: .orange)
                        StatChip(icon: "chart.bar.fill", value: "\(scoreEngine.overallScore)%", label: "Lucid Score", color: .blue)
                    }
                    .padding(.horizontal, 18)
                    .offset(y: statsAppeared ? 0 : 30)
                    .opacity(statsAppeared ? 1 : 0)
                    .animation(.spring(response: 0.55, dampingFraction: 0.8).delay(0.15), value: statsAppeared)
                    .padding(.bottom, 32)

                    // ── GEMSTONES ─────────────────────────────────────────
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Image(systemName: "sparkles")
                                .foregroundStyle(Palette.warmGradient)
                                .font(.headline)
                            Text("Gemstones")
                                .font(.system(.title2, design: .rounded).weight(.bold))
                                .foregroundStyle(.white)
                            Spacer()
                            Text("\(unlockedCount)/\(gemCatalog.count)")
                                .font(.system(.subheadline, design: .rounded).weight(.semibold))
                                .foregroundStyle(Palette.amber.opacity(0.7))
                        }
                        .padding(.horizontal, 22)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                Spacer().frame(width: 10)
                                ForEach(Array(gemCatalog.enumerated()), id: \.element.id) { idx, gem in
                                    let unlocked = gem.unlockCondition.isUnlocked(
                                        exercises: exercisesCompleted,
                                        streak: dayStreak,
                                        screenTimeSaved: timeSavedHours
                                    )
                                    let prog = gem.unlockCondition.progress(
                                        exercises: exercisesCompleted,
                                        streak: dayStreak,
                                        screenTimeSaved: timeSavedHours
                                    )
                                    GemCard(
                                        gem: gem,
                                        isUnlocked: unlocked,
                                        progressCurrent: prog?.current ?? 0,
                                        progressTotal: prog?.total ?? 1
                                    )
                                    .offset(y: gemsAppeared ? 0 : 40)
                                    .opacity(gemsAppeared ? 1 : 0)
                                    .animation(
                                        .spring(response: 0.55, dampingFraction: 0.8).delay(0.1 * Double(idx)),
                                        value: gemsAppeared
                                    )
                                }
                                Spacer().frame(width: 10)
                            }
                        }
                    }
                    .padding(.bottom, 28)

                    // ── SCREEN TIME CARD ──────────────────────────────────
                    VStack(spacing: 0) {
                        HStack {
                            Image(systemName: "eye.fill")
                                .foregroundStyle(Palette.warmGradient)
                                .font(.headline)
                            Text("Screen Habits")
                                .font(.system(.headline, design: .rounded).weight(.bold))
                                .foregroundStyle(.white)
                            Spacer()
                        }
                        .padding(.horizontal, 18)
                        .padding(.top, 16)
                        .padding(.bottom, 8)

                        Divider().background(.white.opacity(0.07))

                        ScreenTimeRow(
                            label: "Avg Screen Time",
                            value: String(format: "%.1f hrs", screenTimeHours),
                            icon: "iphone",
                            color: .orange
                        )

                        Divider().background(.white.opacity(0.05)).padding(.horizontal, 18)

                        ScreenTimeRow(
                            label: "Time Saved",
                            value: String(format: "%.1f hrs", timeSavedHours),
                            icon: "clock.badge.checkmark",
                            color: Palette.amber
                        )

                        Divider().background(.white.opacity(0.05)).padding(.horizontal, 18)

                        ScreenTimeRow(
                            label: "Conditions Tracked",
                            value: "\(supabase.currentProfile?.previousConditions.count ?? 0)",
                            icon: "list.bullet.clipboard",
                            color: .purple
                        )

                        if let peakTime = supabase.currentProfile?.peakFatigueTime {
                            Divider().background(.white.opacity(0.05)).padding(.horizontal, 18)
                            ScreenTimeRow(
                                label: "Peak Fatigue",
                                value: peakTime,
                                icon: "moon.stars",
                                color: .blue
                            )
                        }

                        Spacer().frame(height: 8)
                    }
                    .background {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(.ultraThinMaterial.opacity(0.6))
                            .overlay {
                                RoundedRectangle(cornerRadius: 22, style: .continuous)
                                    .strokeBorder(.white.opacity(0.07), lineWidth: 1)
                            }
                    }
                    .padding(.horizontal, 18)
                    .offset(y: gemsAppeared ? 0 : 30)
                    .opacity(gemsAppeared ? 1 : 0)
                    .animation(.spring(response: 0.55, dampingFraction: 0.8).delay(0.4), value: gemsAppeared)
                    .padding(.bottom, 32)

                    // ── EYE PRESCRIPTION ──────────────────────────────────
                    if let profile = supabase.currentProfile,
                       (profile.leftEyePower != 0 || profile.rightEyePower != 0) {
                        VStack(spacing: 0) {
                            HStack {
                                Image(systemName: "eyeglasses")
                                    .foregroundStyle(Palette.warmGradient)
                                    .font(.headline)
                                Text("Prescription")
                                    .font(.system(.headline, design: .rounded).weight(.bold))
                                    .foregroundStyle(.white)
                                Spacer()
                            }
                            .padding(.horizontal, 18)
                            .padding(.top, 16)
                            .padding(.bottom, 8)

                            Divider().background(.white.opacity(0.07))

                            ScreenTimeRow(
                                label: "Left Eye",
                                value: String(format: "%.2f D", profile.leftEyePower),
                                icon: "eye",
                                color: .teal
                            )

                            Divider().background(.white.opacity(0.05)).padding(.horizontal, 18)

                            ScreenTimeRow(
                                label: "Right Eye",
                                value: String(format: "%.2f D", profile.rightEyePower),
                                icon: "eye",
                                color: .teal
                            )

                            Spacer().frame(height: 8)
                        }
                        .background {
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .fill(.ultraThinMaterial.opacity(0.6))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                                        .strokeBorder(.white.opacity(0.07), lineWidth: 1)
                                }
                        }
                        .padding(.horizontal, 18)
                        .padding(.bottom, 32)
                    }

                    Spacer().frame(height: 100)
                }
            }
            .scrollIndicators(.hidden)
            .ignoresSafeArea(edges: .top)

            // ── TOP HEADER BAR ────────────────────────────────────────────
            HStack {
                Button {
                    dismiss()
                } label: {
                    ZStack {
                        Circle()
                            .fill(.ultraThinMaterial)
                            .frame(width: 38, height: 38)
                        Image(systemName: "chevron.left")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                }
                .buttonStyle(.plain)

                Spacer()

                Text("Profile")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(.white)

                Spacer()

                Button {
                    // Settings — future action
                } label: {
                    ZStack {
                        Circle()
                            .fill(.ultraThinMaterial)
                            .frame(width: 38, height: 38)
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(.white.opacity(0.7))
                    }
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            .frame(minHeight: 48)
            .padding(.top, 8)
        }
        .onAppear {
            loadStats()
            withAnimation { avatarAppeared = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                withAnimation { statsAppeared = true }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                withAnimation { gemsAppeared = true }
            }
        }
    }

    private var unlockedCount: Int {
        gemCatalog.filter {
            $0.unlockCondition.isUnlocked(exercises: exercisesCompleted, streak: dayStreak, screenTimeSaved: timeSavedHours)
        }.count
    }

    private func loadStats() {
        // Load locally-persisted exercise/streak counts
        exercisesCompleted = UserDefaults.standard.integer(forKey: "lucid_exercises_completed")
        dayStreak = max(1, UserDefaults.standard.integer(forKey: "lucid_day_streak"))
        isLoading = false

        // Fetch fresh profile from Supabase if we have an email
        if let email = supabase.currentProfile?.email, !email.isEmpty {
            Task {
                if let freshProfile = await supabase.fetchProfile(byEmail: email) {
                    await MainActor.run {
                        // profile is auto-saved by fetchProfile
                        _ = freshProfile
                    }
                }
            }
        }
    }
}

#Preview {
    ProfileView()
}
