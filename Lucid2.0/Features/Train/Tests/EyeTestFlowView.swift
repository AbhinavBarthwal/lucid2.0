//
//  EyeTestFlowView.swift
//  Lucid2.0
//
//  Runs the eye test battery one test after another: the OSDI questionnaire,
//  then the Landolt C acuity test. Hosts the storyboard-backed UIKit tests and
//  records each result as it finishes, so a half-finished battery resumes at the
//  next test instead of starting over.
//

import ARKit
import SwiftUI
import UIKit

public struct EyeTestFlowView: View {
    public let onDismiss: () -> Void

    @State private var manager = TestScheduleManager.shared
    @State private var stage: Stage

    private enum Stage: Equatable {
        case test(String)       // TestDefinition.id
        case handoff(String)    // id of the test that was just completed
        case finished
    }

    public init(onDismiss: @escaping () -> Void) {
        self.onDismiss = onDismiss
        let first = TestScheduleManager.shared.nextTest ?? TestDefinition.osdi
        _stage = State(initialValue: .test(first.id))
    }

    public var body: some View {
        ZStack(alignment: .topTrailing) {
            Color.black.ignoresSafeArea()

            content
                .transition(.opacity)

            if stage != .finished {
                Button(action: onDismiss) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 28, weight: .semibold))
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(.white, Color.black.opacity(0.5))
                        .padding(16)
                }
                .accessibilityLabel("Close test")
            }
        }
        .animation(.easeInOut(duration: 0.35), value: stage)
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private var content: some View {
        switch stage {
        case .test(let id) where id == TestDefinition.osdi.id:
            OSDITestRepresentable(onCompleted: osdiFinished)
                .ignoresSafeArea()
                .id(id)

        case .test:
            if ARFaceTrackingConfiguration.isSupported {
                LandoltTestRepresentable(onCompleted: landoltFinished)
                    .ignoresSafeArea()
                    .id(TestDefinition.landoltC.id)
            } else {
                TestInterstitial(
                    symbol: "faceid",
                    title: "TrueDepth camera needed",
                    message: "The Visual Acuity test tracks which eye is closed with the front TrueDepth camera, which this device doesn't have.",
                    buttonTitle: "Close",
                    action: onDismiss
                )
            }

        case .handoff(let finishedID):
            let finished = TestDefinition.sequence.first { $0.id == finishedID } ?? .osdi
            let next = manager.nextTest ?? .landoltC
            TestInterstitial(
                symbol: "checkmark.circle.fill",
                title: "\(finished.title) done",
                message: "Up next: \(next.title) (\(next.methodName)), about \(next.estimatedMinutes) min.",
                buttonTitle: "Continue",
                action: { stage = .test(next.id) }
            )

        case .finished:
            TestInterstitial(
                symbol: "sparkles",
                title: "Eye tests complete",
                message: "Your results are in and your Lucid Score has been updated.",
                buttonTitle: "Done",
                action: onDismiss
            )
        }
    }

    // MARK: - Results

    private func osdiFinished(score: Double, severity: String) {
        manager.completeOSDI(score: score, severity: severity)
        advance(after: .osdi)
    }

    private func landoltFinished(leftPoints: Int, rightPoints: Int) {
        manager.completeLandolt(leftPoints: leftPoints, rightPoints: rightPoints)
        advance(after: .landoltC)
    }

    private func advance(after finished: TestDefinition) {
        stage = manager.isTestDue ? .handoff(finished.id) : .finished
    }
}

// MARK: - Interstitial

private struct TestInterstitial: View {
    let symbol: String
    let title: String
    let message: String
    let buttonTitle: String
    let action: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(systemName: symbol)
                .font(.system(size: 54, weight: .semibold))
                .foregroundStyle(Palette.warmGradient)
                .symbolEffect(.bounce, options: .nonRepeating)
            Text(title)
                .font(.system(.title, design: .rounded).weight(.bold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
            Text(message)
                .font(.body)
                .foregroundStyle(Color.white.opacity(0.7))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Spacer()
            Button(action: action) {
                Text(buttonTitle)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(Color.black)
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .background(Capsule().fill(Palette.warmGradient))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 28)
        .padding(.bottom, 32)
    }
}

// MARK: - UIKit hosts

private struct OSDITestRepresentable: UIViewControllerRepresentable {
    let onCompleted: (Double, String) -> Void

    func makeUIViewController(context: Context) -> UIViewController {
        let vc = UIStoryboard(name: "OSDI", bundle: nil).instantiateInitialViewController()
        (vc as? OSDIViewController)?.onTestCompleted = onCompleted
        return vc ?? UIViewController()
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
        (uiViewController as? OSDIViewController)?.onTestCompleted = onCompleted
    }
}

private struct LandoltTestRepresentable: UIViewControllerRepresentable {
    let onCompleted: (Int, Int) -> Void

    func makeUIViewController(context: Context) -> UIViewController {
        let vc = UIStoryboard(name: "LandoltC", bundle: nil).instantiateInitialViewController()
        (vc as? LandoltCViewController)?.onTestCompleted = onCompleted
        return vc ?? UIViewController()
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
        (uiViewController as? LandoltCViewController)?.onTestCompleted = onCompleted
    }
}
