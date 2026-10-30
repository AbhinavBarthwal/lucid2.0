//
//  SettingsFlowView.swift
//  Lucid2.0
//
//  SwiftUI host for the storyboard Settings screens (medical profile,
//  notifications, exercise goal, report sharing, about and help).
//

import SwiftUI
import UIKit

public struct SettingsFlowView: View {
    public let onDismiss: () -> Void

    public init(onDismiss: @escaping () -> Void) {
        self.onDismiss = onDismiss
    }

    public var body: some View {
        SettingsRepresentable(onDismiss: onDismiss)
            .ignoresSafeArea()
            .preferredColorScheme(.dark)
    }
}

private struct SettingsRepresentable: UIViewControllerRepresentable {
    let onDismiss: () -> Void

    func makeUIViewController(context: Context) -> UIViewController {
        SettingsProfileBridge.seedUser()

        guard let nav = UIStoryboard(name: "Settings", bundle: nil).instantiateInitialViewController() as? UINavigationController else {
            return UIViewController()
        }
        nav.navigationBar.tintColor = .accent
        nav.viewControllers.first?.navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Done",
            primaryAction: UIAction { _ in onDismiss() }
        )
        return nav
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}
