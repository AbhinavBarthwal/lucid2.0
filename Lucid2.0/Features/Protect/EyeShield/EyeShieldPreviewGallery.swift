//
//  EyeShieldPreviewGallery.swift
//  Lucid2.0
//
//  Created by Antigravity on 14/10/26.
//

import SwiftUI

/// Comprehensive Xcode Previews showcase for the 20-20-20 Eye Shield suite.
/// Allows rapid verification of all components, Dynamic Island states, and mandala choreography in one place.
public struct EyeShieldPreviewGallery: View {
    @State private var selectedTab: GalleryTab = .mandala
    @State private var engine = MandalaAnimationEngine()
    
    public enum GalleryTab: String, CaseIterable, Identifiable {
        case mandala = "Mandala"
        case session = "Break Session"
        case configCard = "Protect Card"
        case homeCard = "Home Card"
        case dynamicIsland = "Dynamic Island"
        
        public var id: String { rawValue }
    }
    
    public init() {}
    
    public var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Segmented Tab Picker
                    Picker("Component", selection: $selectedTab) {
                        ForEach(GalleryTab.allCases) { tab in
                            Text(tab.rawValue).tag(tab)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding()
                    .background(Color.white.opacity(0.05))
                    
                    // Tab Content
                    ScrollView {
                        VStack(spacing: 24) {
                            switch selectedTab {
                            case .mandala:
                                mandalaShowcase
                            case .session:
                                sessionShowcase
                            case .configCard:
                                configCardShowcase
                            case .homeCard:
                                homeCardShowcase
                            case .dynamicIsland:
                                dynamicIslandShowcase
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Eye Shield Showcase")
            .navigationBarTitleDisplayMode(.inline)
            .preferredColorScheme(.dark)
        }
    }
    
    // MARK: - 1. Mandala Showcase
    private var mandalaShowcase: some View {
        VStack(spacing: 20) {
            Text("Interactive Sacred Mandala")
                .font(.headline)
                .foregroundStyle(.white)
            
            MandalaView(engine: engine)
                .frame(width: 300, height: 300)
            
            Text("State Transitions:")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            
            HStack(spacing: 8) {
                Button("Breathing") { engine.transitionTo(.breathing) }
                    .buttonStyle(.borderedProminent).tint(Palette.amber)
                Button("Verified") { engine.transitionTo(.verified) }
                    .buttonStyle(.borderedProminent).tint(.brandMint)
                Button("Nudge") { engine.transitionTo(.nudge(count: 1)) }
                    .buttonStyle(.borderedProminent).tint(Palette.ember)
                Button("Bloom") { engine.transitionTo(.blooming) }
                    .buttonStyle(.borderedProminent).tint(Palette.honey)
            }
            .font(.caption.weight(.bold))
            
            Text("Progress: \(Int(engine.breathProgress * 100))% • Scale: \(String(format: "%.2f", engine.combinedScale))×")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }
    
    // MARK: - 2. Session Showcase
    private var sessionShowcase: some View {
        VStack(spacing: 16) {
            Text("Full-Screen Break Session")
                .font(.headline)
                .foregroundStyle(.white)
            
            // Frame container mocking full screen inside preview
            ZStack {
                MandalaBreakView()
            }
            .frame(height: 640)
            .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 32, style: .continuous)
                    .stroke(Color.white.opacity(0.15), lineWidth: 1)
            )
        }
    }
    
    // MARK: - 3. Config Card Showcase
    private var configCardShowcase: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Protect Tab Configuration Card")
                .font(.headline)
                .foregroundStyle(.white)
            
            EyeShieldConfigCard()
        }
    }
    
    // MARK: - 4. Home Card Showcase
    private var homeCardShowcase: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Home Tab Feed Card")
                .font(.headline)
                .foregroundStyle(.white)
            
            EyeShieldStatusCard()
        }
    }
    
    // MARK: - 5. Dynamic Island Showcase
    private var dynamicIslandShowcase: some View {
        VStack(spacing: 24) {
            Text("Dynamic Island & Lock Screen")
                .font(.headline)
                .foregroundStyle(.white)
            
            // Expanded
            VStack(alignment: .leading, spacing: 8) {
                Text("Expanded")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
                
                ZStack {
                    Color.black
                    EyeShieldExpandedContentView(
                        state: EyeShieldAttributes.ContentState(
                            breakEndTime: Date().addingTimeInterval(14),
                            isBreakActive: true,
                            totalSeconds: 20,
                            secondsRemaining: 14,
                            isCameraVerified: true,
                            breakCountToday: 3,
                            statusMessage: "Resting ciliary muscles (20+ ft focus)"
                        )
                    )
                    .padding()
                }
                .frame(width: 360, height: 160)
                .clipShape(RoundedRectangle(cornerRadius: 38, style: .continuous))
            }
            
            // Compact
            VStack(alignment: .leading, spacing: 8) {
                Text("Compact")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
                
                HStack(spacing: 8) {
                    EyeShieldCompactLeadingView()
                    Spacer()
                    EyeShieldCompactTrailingView(
                        state: EyeShieldAttributes.ContentState(
                            breakEndTime: Date().addingTimeInterval(14),
                            isBreakActive: true,
                            totalSeconds: 20,
                            secondsRemaining: 14,
                            isCameraVerified: true,
                            breakCountToday: 3,
                            statusMessage: "Look 20 feet away"
                        )
                    )
                }
                .frame(width: 220, height: 37)
                .background(Color.black)
                .clipShape(Capsule())
            }
            
            // Minimal
            VStack(alignment: .leading, spacing: 8) {
                Text("Minimal")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
                
                MiniMandalaIcon()
                    .frame(width: 37, height: 37)
                    .background(Color.black)
                    .clipShape(Circle())
            }
            
            // Lock Screen Banner
            VStack(alignment: .leading, spacing: 8) {
                Text("Lock Screen Banner")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
                
                EyeShieldLockScreenView(
                    state: EyeShieldAttributes.ContentState(
                        breakEndTime: Date().addingTimeInterval(14),
                        isBreakActive: true,
                        totalSeconds: 20,
                        secondsRemaining: 14,
                        isCameraVerified: true,
                        breakCountToday: 3,
                        statusMessage: "Ciliary muscles resting • Gaze verified (20+ ft)"
                    )
                )
            }
        }
    }
}

#Preview("Complete Eye Shield Showcase Gallery") {
    EyeShieldPreviewGallery()
}
