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
    case timer
}

public struct ContentView: View {
    @State private var selectedTab: AppTab = .home
    @State private var blockingVM = AppBlockingViewModel()

    public init() {}

    public var body: some View {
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

                ProtectView()
                    .tabItem {
                        Label("Care", systemImage: "shield.fill")
                    }
                    .tag(AppTab.care)

                TrainView()
                    .tabItem {
                        Label("Timer", systemImage: "play.circle.fill")
                    }
                    .tag(AppTab.timer)
            }
            .tint(Palette.amber)

            // Floating Unblock Pill pinned above the tab bar on Home
            if selectedTab == .home {
                UnblockPill(viewModel: blockingVM)
                    .padding(.bottom, 62)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .preferredColorScheme(.dark)
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: selectedTab)
    }
}

#Preview {
    ContentView()
}
