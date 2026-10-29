//
//  ContentView.swift
//  Lucid2.0
//
//  Created by Abhinav Barthwal on 07/09/26.
//

import SwiftUI

public enum AppTab: Hashable {
    case home
    case care
    case protect
}

public struct ContentView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding: Bool = false
    @State private var selectedTab: AppTab = .home
    @State private var blockingVM = AppBlockingViewModel()
    @State private var eyeShieldService = EyeShieldService.shared

    public init() {}

    public var body: some View {
        Group {
            if !hasCompletedOnboarding {
                OnboardingFlowCoordinator {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
                        hasCompletedOnboarding = true
                    }
                }
            } else {
                mainAppView
            }
        }
        .preferredColorScheme(.dark)
    }

    private var mainAppView: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                HomeView(
                    blockingVM: blockingVM,
                    onOpenCareTab: {
                        selectedTab = .care
                    }
                )
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(AppTab.home)

                TrainView()
                    .tabItem {
                        Label("Care", systemImage: "shield.fill")
                    }
                    .tag(AppTab.care)

                ProtectView()
                    .tabItem {
                        Label("Protect", systemImage: "eye.fill")
                    }
                    .tag(AppTab.protect)
            }
            .tint(Palette.amber)

            // Floating Unblock Pill pinned above the tab bar on Home
            if selectedTab == .home {
                UnblockPill(viewModel: blockingVM)
                    .padding(.bottom, 62)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: selectedTab)
        .alert(
            "App Blocking",
            isPresented: Binding(
                get: { blockingVM.errorMessage != nil },
                set: { if !$0 { blockingVM.errorMessage = nil } }
            )
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(blockingVM.errorMessage ?? "")
        }
        .fullScreenCover(isPresented: $eyeShieldService.isBreakActive) {
            MandalaBreakView()
        }
    }
}

#Preview {
    ContentView()
}
