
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

// MARK: - Gem Styling

private extension GemAward {
    /// Signature colour used for glow, tint and progress of each award.
    var accent: Color {
        switch id {
        case "first":       return Color(red: 0.55, green: 0.85, blue: 0.95)
        case "radiant":     return Color(red: 1.00, green: 0.66, blue: 0.20)
        case "persevering": return Color(red: 0.68, green: 0.42, blue: 0.95)
        case "driven":      return Color(red: 0.62, green: 0.66, blue: 0.78)
        case "vitality":    return Color(red: 0.20, green: 0.84, blue: 0.55)
        case "clarity":     return Color(red: 0.25, green: 0.52, blue: 1.00)
        case "mastery":     return Color(red: 1.00, green: 0.28, blue: 0.35)
        default:            return Color(red: 0.80, green: 0.92, blue: 1.00)
        }
    }
}

// MARK: - Award Card (large, glass, 3D carousel item)

private struct AwardCard: View {
    let gem: GemAward
    let isUnlocked: Bool
    let current: Int
    let total: Int

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var fraction: Double { total > 0 ? Double(current) / Double(total) : 0 }
    private var phaseSeed: Double { Double(abs(gem.id.hashValue % 100)) / 100 * 6 }

    var body: some View {
        VStack(spacing: 14) {
            ZStack {
                // Coloured aura behind the gem
                Circle()
                    .fill(RadialGradient(colors: [gem.accent.opacity(isUnlocked ? 0.55 : 0.22), .clear],
                                         center: .center, startRadius: 4, endRadius: 140))
                    .frame(width: 280, height: 280)

                if isUnlocked { SparkleField(color: gem.accent).frame(width: 220, height: 220) }

                TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: reduceMotion)) { timeline in
                    let t = reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate + phaseSeed
                    Image(gem.imageName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 215, height: 215)
                        .saturation(isUnlocked ? 1 : 0.2)
                        .opacity(isUnlocked ? 1 : 0.62)
                        .shadow(color: gem.accent.opacity(isUnlocked ? 0.7 : 0), radius: 24, y: 10)
                        .rotation3DEffect(.degrees(isUnlocked ? 10 * sin(t * 1.1) : 0), axis: (x: 0, y: 1, z: 0))
                        .offset(y: 7 * sin(t * 1.4))
                }
                .overlay {
                    if !isUnlocked {
                        Image(systemName: "lock.fill")
                            .font(.title)
                            .foregroundStyle(.white.opacity(0.85))
                            .padding(14)
                            .glassEffect(.regular, in: .circle)
                    }
                }
            }
            .frame(height: 230)

            VStack(spacing: 4) {
                Text(gem.displayName)
                    .font(.system(.title2, design: .rounded).weight(.bold))
                Text(gem.unlockDescription)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .frame(minHeight: 34, alignment: .top)
            }

            if isUnlocked {
                Label("Unlocked", systemImage: "checkmark.seal.fill")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(gem.accent)
            } else {
                VStack(spacing: 5) {
                    ProgressView(value: fraction)
                        .tint(gem.accent)
                    Text("\(current) of \(total)")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 12)
            }
        }
        .padding(.vertical, 22)
        .padding(.horizontal, 16)
        .frame(width: 270)
        .glassEffect(.regular.tint(gem.accent.opacity(isUnlocked ? 0.18 : 0.05)),
                     in: RoundedRectangle(cornerRadius: 36, style: .continuous))
        .overlay {
            if isUnlocked {
                ShimmerSweep(period: 6)
                    .clipShape(RoundedRectangle(cornerRadius: 36, style: .continuous))
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: 36, style: .continuous)
                .strokeBorder(
                    LinearGradient(colors: [gem.accent.opacity(isUnlocked ? 0.6 : 0.15), .white.opacity(0.05)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: 1
                )
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(gem.displayName), \(isUnlocked ? "unlocked" : "locked, \(current) of \(total)")")
    }
}

// MARK: - Sparkles

private struct SparkleField: View {
    let color: Color
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: reduceMotion)) { timeline in
            Canvas { ctx, size in
                let t = timeline.date.timeIntervalSinceReferenceDate
                for i in 0..<9 {
                    let seed = Double(i) * 1.7
                    let angle = seed * 2.3
                    let radius = (0.32 + 0.16 * Double(i % 3)) * size.width
                    let x = size.width / 2 + cos(angle) * radius
                    let y = size.height / 2 + sin(angle) * radius * 0.9
                    let twinkle = max(0, sin(t * 1.6 + seed * 3))
                    let r = 1.2 + 2.6 * twinkle
                    ctx.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)),
                             with: .color(color.opacity(0.25 + 0.75 * twinkle)))
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

// MARK: - Award Detail Sheet

private struct AwardDetailSheet: View {
    let gem: GemAward
    let isUnlocked: Bool
    let current: Int
    let total: Int
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                ZStack {
                    Circle()
                        .fill(RadialGradient(colors: [gem.accent.opacity(isUnlocked ? 0.5 : 0.1), .clear],
                                             center: .center, startRadius: 4, endRadius: 170))
                        .frame(width: 340, height: 340)
                    Image(gem.imageName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 230, height: 230)
                        .grayscale(isUnlocked ? 0 : 1)
                        .opacity(isUnlocked ? 1 : 0.45)
                        .shadow(color: gem.accent.opacity(isUnlocked ? 0.7 : 0), radius: 30, y: 12)
                }
                .frame(height: 260)

                Text(gem.displayName)
                    .font(.system(.largeTitle, design: .rounded).weight(.bold))
                Text(gem.unlockDescription)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                if isUnlocked {
                    Label("Unlocked", systemImage: "checkmark.seal.fill")
                        .font(.headline)
                        .foregroundStyle(gem.accent)
                } else {
                    Gauge(value: Double(current), in: 0...Double(max(total, 1))) {
                        Text("Progress")
                    } currentValueLabel: {
                        Text("\(current)")
                    }
                    .gaugeStyle(.accessoryCircularCapacity)
                    .tint(gem.accent)
                    .scaleEffect(1.5)
                    .padding(.top, 8)
                    Text("\(current) of \(total)")
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(.secondary)
                        .padding(.top, 8)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
        .presentationDetents([.large])
        .presentationBackground(.ultraThinMaterial)
    }
}

// MARK: - ProfileView

public struct ProfileView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var supabase = SupabaseService.shared
    @State private var scoreEngine = LucidScoreEngine.shared
    @State private var tests = TestScheduleManager.shared
    @State private var exercisesCompleted: Int = 0
    @State private var dayStreak: Int = 1
    @State private var selectedGem: GemAward?
    @State private var showSettings = false

    private var profile: UserProfile? { supabase.currentProfile }

    private var profileName: String {
        if let name = profile?.name, !name.isEmpty { return name }
        return "Explorer"
    }

    private var initials: String {
        guard let name = profile?.name, !name.isEmpty else { return "" }
        return name.split(separator: " ").prefix(2).compactMap { $0.first }.map { String($0).uppercased() }.joined()
    }

    private var screenTimeHours: Double { profile?.estimatedDailyScreenTimeHours ?? 6.0 }
    private var actualHours: Double { profile?.actualDailyScreenTimeHours ?? screenTimeHours }
    private var timeSavedHours: Double {
        max(0, screenTimeHours - actualHours + Double(exercisesCompleted) * 0.25)
    }
    private var focusHours: Int { exercisesCompleted * 2 }

    public init() {}

    private func state(for gem: GemAward) -> (unlocked: Bool, current: Int, total: Int) {
        let unlocked = gem.unlockCondition.isUnlocked(
            exercises: exercisesCompleted, streak: dayStreak, screenTimeSaved: timeSavedHours)
        let prog = gem.unlockCondition.progress(
            exercises: exercisesCompleted, streak: dayStreak, screenTimeSaved: timeSavedHours)
        return (unlocked, prog?.current ?? 0, prog?.total ?? 1)
    }

    private var unlockedCount: Int {
        gemCatalog.filter { state(for: $0).unlocked }.count
    }

    public var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            AmbientGlowBackground().ignoresSafeArea()

            ScrollView {
                VStack(spacing: 22) {
                    hero
                    statRow.padding(.horizontal, 20)
                    resultsCard.padding(.horizontal, 20)
                    awardsSection
                    habitsCard.padding(.horizontal, 20)
                    if let p = profile, p.leftEyePower != 0 || p.rightEyePower != 0 {
                        prescriptionCard(p).padding(.horizontal, 20)
                    }
                    settingsRow.padding(.horizontal, 20)
                }
                .padding(.top, 4)
                .padding(.bottom, 40)
            }
            .scrollIndicators(.hidden)
        }
        .safeAreaInset(edge: .top, spacing: 0) { topBar }
        .preferredColorScheme(.dark)
        .sheet(item: $selectedGem) { gem in
            let st = state(for: gem)
            AwardDetailSheet(gem: gem, isUnlocked: st.unlocked, current: st.current, total: st.total)
        }
        .fullScreenCover(isPresented: $showSettings) {
            SettingsFlowView(onDismiss: { showSettings = false })
        }
        .onAppear(perform: loadStats)
    }

    // MARK: Top bar

    private var topBar: some View {
        HStack {
            circleButton("xmark", label: "Close") { dismiss() }
            Spacer()
            circleButton("gearshape.fill", label: "Settings") { showSettings = true }
        }
        .padding(.horizontal, 20)
        .padding(.top, 6)
        .padding(.bottom, 8)
    }

    private func circleButton(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .glassEffect(.regular.interactive(), in: .circle)
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.impact(weight: .light), trigger: showSettings)
        .accessibilityLabel(label)
    }

    // MARK: Hero

    private var hero: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(RadialGradient(colors: [Palette.amber.opacity(0.5), .clear],
                                         center: .center, startRadius: 10, endRadius: 120))
                    .frame(width: 240, height: 240)
                Circle()
                    .fill(Color.clear)
                    .frame(width: 112, height: 112)
                    .glassEffect(.regular.tint(Palette.amber.opacity(0.18)), in: .circle)
                Circle()
                    .strokeBorder(
                        AngularGradient(colors: [Palette.honey, Palette.amber, Palette.ember, Palette.amber, Palette.honey],
                                        center: .center),
                        lineWidth: 3.5
                    )
                    .frame(width: 112, height: 112)
                Group {
                    if initials.isEmpty {
                        Image(systemName: "person.fill")
                    } else {
                        Text(initials)
                    }
                }
                .font(.system(size: 40, weight: .bold, design: .rounded))
                .foregroundStyle(Palette.warmGradient)
            }
            .frame(height: 120)

            VStack(spacing: 4) {
                Text(profileName)
                    .font(.system(.title, design: .rounded).weight(.bold))
                    .foregroundStyle(.white)
                if let email = profile?.email, !email.isEmpty {
                    Text(email)
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.55))
                }
            }

            HStack(spacing: 8) {
                chip(scoreEngine.scoreTierDescription, symbol: "sparkles")
                if let since = profile?.createdAt {
                    chip("Since \(since.formatted(.dateTime.month(.abbreviated).year()))", symbol: "calendar")
                }
            }
            .padding(.top, 2)
        }
    }

    private func chip(_ text: String, symbol: String) -> some View {
        Label(text, systemImage: symbol)
            .font(.caption.weight(.semibold))
            .foregroundStyle(.white.opacity(0.85))
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .glassEffect(.regular, in: .capsule)
    }

    // MARK: Stats

    private var statRow: some View {
        HStack(spacing: 12) {
            StatTile(symbol: "scope", value: "\(focusHours)", label: "Focus hrs",
                     tint: Palette.amber, fraction: Double(min(focusHours, 50)) / 50)
            StatTile(symbol: "flame.fill", value: "\(dayStreak)", label: "Day streak",
                     tint: Palette.ember, fraction: Double(min(dayStreak, 30)) / 30)
            StatTile(symbol: "waveform.path.ecg",
                     value: scoreEngine.calibratedOverallScore.map(String.init) ?? "–",
                     label: "Lucid score",
                     tint: Color(red: 0.35, green: 0.60, blue: 1.0),
                     fraction: Double(scoreEngine.calibratedOverallScore ?? 0) / 100)
        }
    }

    // MARK: Latest test results

    private var snellen: String? {
        guard let acuity = tests.landoltAcuity else { return nil }
        let table = ["20/200", "20/100", "20/70", "20/50", "20/40", "20/25", "20/20"]
        return table[min(max(Int(acuity.rounded()), 0), table.count - 1)]
    }

    private func severityColor(_ severity: String) -> Color {
        switch severity {
        case "Normal":   return Color(red: 0.30, green: 0.85, blue: 0.55)
        case "Mild":     return Color(red: 1.00, green: 0.85, blue: 0.30)
        case "Moderate": return Palette.ember
        default:         return Color(red: 1.00, green: 0.35, blue: 0.35)
        }
    }

    private var resultsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionTitle("Latest eye tests", trailing: "\(tests.completedCount) of \(tests.testsCount) done")

            VStack(spacing: 0) {
                resultRow(symbol: "drop.fill", title: TestDefinition.osdi.title, method: TestDefinition.osdi.methodName,
                          value: tests.osdiScore.map { String(format: "%.0f", $0) },
                          badge: tests.osdiSeverity)
                Divider().overlay(Color.white.opacity(0.08)).padding(.leading, 52)
                resultRow(symbol: "eye.fill", title: TestDefinition.landoltC.title, method: TestDefinition.landoltC.methodName,
                          value: snellen, badge: nil)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardBackground(top: Palette.cardTop, bottom: Palette.cardBottom, corner: 26)
    }

    private func resultRow(symbol: String, title: String, method: String, value: String?, badge: String?) -> some View {
        HStack(spacing: 14) {
            Image(systemName: symbol)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Palette.amber)
                .frame(width: 38, height: 38)
                .background(Circle().fill(Palette.amber.opacity(0.15)))

            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(.white)
                Text(method).font(.caption).foregroundStyle(.white.opacity(0.5))
            }
            Spacer(minLength: 8)

            if let value {
                VStack(alignment: .trailing, spacing: 3) {
                    Text(value)
                        .font(.system(.title3, design: .rounded).weight(.bold))
                        .foregroundStyle(.white)
                    if let badge {
                        Text(badge)
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(severityColor(badge))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(severityColor(badge).opacity(0.16)))
                    }
                }
            } else {
                Text("Not taken yet")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.white.opacity(0.4))
            }
        }
        .padding(.vertical, 10)
        .accessibilityElement(children: .combine)
    }

    // MARK: Awards

    private var awardsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionTitle("Awards", trailing: "\(unlockedCount) of \(gemCatalog.count)")
                .padding(.horizontal, 24)

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 18) {
                    ForEach(gemCatalog) { gem in
                        let st = state(for: gem)
                        Button {
                            selectedGem = gem
                        } label: {
                            AwardCard(gem: gem, isUnlocked: st.unlocked, current: st.current, total: st.total)
                        }
                        .buttonStyle(.plain)
                        .scrollTransition(axis: .horizontal) { content, phase in
                            content
                                .scaleEffect(phase.isIdentity ? 1 : 0.86)
                                .rotation3DEffect(.degrees(phase.value * -22), axis: (x: 0, y: 1, z: 0), perspective: 0.6)
                                .opacity(phase.isIdentity ? 1 : 0.55)
                        }
                    }
                }
                .scrollTargetLayout()
                .padding(.vertical, 8)
            }
            .scrollTargetBehavior(.viewAligned)
            .contentMargins(.horizontal, 20, for: .scrollContent)
            .sensoryFeedback(.selection, trigger: selectedGem?.id)
        }
    }

    // MARK: Habits & prescription

    private var habitsCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionTitle("Screen habits")
            VStack(spacing: 0) {
                infoRow("iphone", "Average screen time", String(format: "%.1f hrs", screenTimeHours))
                rowDivider
                infoRow("clock.badge.checkmark", "Time saved", String(format: "%.1f hrs", timeSavedHours))
                rowDivider
                infoRow("list.bullet.clipboard", "Conditions tracked", "\(profile?.previousConditions.count ?? 0)")
                if let peak = profile?.peakFatigueTime {
                    rowDivider
                    infoRow("moon.stars", "Peak fatigue", peak)
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardBackground(top: Palette.cardTop, bottom: Palette.cardBottom, corner: 26)
    }

    private func prescriptionCard(_ p: UserProfile) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionTitle("Prescription")
            VStack(spacing: 0) {
                infoRow("eye", "Left eye", String(format: "%.2f D", p.leftEyePower))
                rowDivider
                infoRow("eye", "Right eye", String(format: "%.2f D", p.rightEyePower))
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardBackground(top: Palette.cardTop, bottom: Palette.cardBottom, corner: 26)
    }

    private var rowDivider: some View {
        Divider().overlay(Color.white.opacity(0.08)).padding(.leading, 34)
    }

    private func infoRow(_ symbol: String, _ title: String, _ value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.subheadline)
                .foregroundStyle(Palette.amber)
                .frame(width: 22)
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.85))
            Spacer(minLength: 8)
            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }

    // MARK: Settings

    private var settingsRow: some View {
        Button { showSettings = true } label: {
            HStack(spacing: 14) {
                Image(systemName: "gearshape.fill")
                    .font(.title3)
                    .foregroundStyle(Palette.amber)
                    .frame(width: 46, height: 46)
                    .glassEffect(.regular, in: .circle)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Settings").font(.headline).foregroundStyle(.white)
                    Text("Medical profile, notifications, exercise goal and your eye health report")
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.6))
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 8)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.35))
            }
            .padding(16)
            .frame(maxWidth: .infinity)
            .cardBackground(top: Palette.cardTop, bottom: Palette.cardBottom, corner: 26)
            .contentShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func sectionTitle(_ title: String, trailing: String? = nil) -> some View {
        HStack {
            Text(title)
                .font(.system(.title3, design: .rounded).weight(.bold))
                .foregroundStyle(.white)
            Spacer()
            if let trailing {
                Text(trailing)
                    .font(.footnote.weight(.medium).monospacedDigit())
                    .foregroundStyle(.white.opacity(0.5))
            }
        }
    }

    private func loadStats() {
        exercisesCompleted = UserDefaults.standard.integer(forKey: "lucid_exercises_completed")
        dayStreak = max(1, UserDefaults.standard.integer(forKey: "lucid_day_streak"))
        tests.checkDueStatus()

        // Refresh the stored profile from Supabase when we know who the user is
        if let email = supabase.currentProfile?.email, !email.isEmpty {
            Task { _ = await supabase.fetchProfile(byEmail: email) }
        }
    }
}

// MARK: - Stat Tile

private struct StatTile: View {
    let symbol: String
    let value: String
    let label: String
    let tint: Color
    let fraction: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: symbol)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(tint)
                .frame(width: 32, height: 32)
                .background(Circle().fill(tint.opacity(0.18)))

            Text(value)
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .contentTransition(.numericText())

            Text(label)
                .font(.caption.weight(.medium))
                .foregroundStyle(.white.opacity(0.6))

            Capsule()
                .fill(Color.white.opacity(0.1))
                .frame(height: 4)
                .overlay(alignment: .leading) {
                    GeometryReader { geo in
                        Capsule().fill(tint).frame(width: geo.size.width * min(max(fraction, 0), 1))
                    }
                }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardBackground(top: Palette.cardTop, bottom: Palette.cardBottom, corner: 22)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    ProfileView()
}
