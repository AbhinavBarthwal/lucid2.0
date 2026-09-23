//
//  HomeView.swift
//  Lucid2.0
//
//  Created by Antigravity on 20/09/26.
//

import SwiftUI
import UserNotifications

private struct HomeScrollOffsetKey: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

public struct HomeView: View {
    @Bindable public var blockingVM: AppBlockingViewModel
    public var onOpenCareTab: (() -> Void)? = nil

    @State private var scrollY: CGFloat = 0
    @State private var baseline: CGFloat?
    @State private var showNotificationSetup = true

    public init(blockingVM: AppBlockingViewModel, onOpenCareTab: (() -> Void)? = nil) {
        self.blockingVM = blockingVM
        self.onOpenCareTab = onOpenCareTab
    }

    public var body: some View {
        ZStack(alignment: .top) {
            Color.black.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 0) {
                    ScoreHeroView()

                    VStack(spacing: 18) {
                        // 1. Notification Setup Card (dismissible)
                        if showNotificationSetup {
                            NotificationSetupCard(
                                onEnable: requestNotifications,
                                onDismiss: { withAnimation { showNotificationSetup = false } }
                            )
                            .transition(.scale(scale: 0.95).combined(with: .opacity))
                        }

                        // 2. Zone A: App Blocking Card (Setup state vs Care complete state)
                        if blockingVM.blocks.isEmpty {
                            SetUpAppBlocking(viewModel: blockingVM)
                                .transition(.opacity.combined(with: .scale(scale: 0.98)))
                        } else {
                            CareBlockingCard(
                                viewModel: blockingVM,
                                onOpenCareTab: onOpenCareTab
                            )
                            .transition(.opacity.combined(with: .scale(scale: 0.98)))
                        }

                        // 3. Streak Card
                        StreakCard(count: 0)
                    }
                    .padding(.horizontal, 22)
                    .padding(.top, 18)
                    .padding(.bottom, 130)
                }
                .background(alignment: .top) {
                    CaveBackground().frame(height: 600)
                }
                .background(
                    GeometryReader { geo in
                        Color.clear.preference(key: HomeScrollOffsetKey.self,
                                               value: geo.frame(in: .global).minY)
                    }
                )
            }
            .scrollIndicators(.hidden)
            .ignoresSafeArea(edges: .top)
            .onPreferenceChange(HomeScrollOffsetKey.self) { y in
                if baseline == nil { baseline = y }
                let delta = min(max((baseline ?? y) - y, 0), 120)
                if delta != scrollY { scrollY = delta }
            }

            // Header fade gradient overlay
            LinearGradient(
                stops: [
                    .init(color: .black, location: 0),
                    .init(color: Color.black.opacity(0.94), location: 0.55),
                    .init(color: Color.black.opacity(0), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 165)
            .opacity(Double(min(scrollY / 100, 1)))
            .allowsHitTesting(false)
            .ignoresSafeArea(edges: .top)

            // Top Header Bar
            HomeHeaderBar(streakCount: 0)
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.85), value: showNotificationSetup)
        .animation(.spring(response: 0.45, dampingFraction: 0.85), value: blockingVM.blocks.isEmpty)
        .sheet(isPresented: $blockingVM.showPopup) {
            AppBlockingPopupView(viewModel: blockingVM)
        }
        .onAppear {
            blockingVM.loadBlocks()
        }
    }

    private func requestNotifications() {
        UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
                guard granted else { return }
                DispatchQueue.main.async {
                    withAnimation { showNotificationSetup = false }
                }
            }
    }
}

#Preview {
    HomeView(blockingVM: AppBlockingViewModel())
}
