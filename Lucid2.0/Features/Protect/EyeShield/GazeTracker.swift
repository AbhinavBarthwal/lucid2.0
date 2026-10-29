//
//  GazeTracker.swift
//  Lucid2.0
//
//  Created by Antigravity on 14/10/26.
//

import Foundation
import ARKit
import AVFoundation

/// ARKit-powered gaze detection service for verifying that the user is looking away during 20-20-20 breaks.
/// Uses TrueDepth face tracking and gaze vectors with smooth debouncing and graceful hardware fallbacks.
@Observable
public final class GazeTracker: NSObject, ARSessionDelegate, @unchecked Sendable {
    public static let shared = GazeTracker()
    
    // MARK: - Published State
    public var isTracking: Bool = false
    public var isCameraAvailable: Bool = false
    public var isPermissionGranted: Bool = false
    
    /// User is confirmed to be looking away from the device screen (>20 feet or off-axis)
    public var isLookingAway: Bool = false
    
    /// User is looking directly at the device screen during a break
    public var isLookingAtScreen: Bool = false
    
    // MARK: - Internal AR Session
    private var arSession: ARSession?
    
    // Debounce timers
    private var awayDetectionStart: Date?
    private var screenDetectionStart: Date?
    
    private let awayConfirmThreshold: TimeInterval = 0.5   // 500ms continuous looking away
    private let screenConfirmThreshold: TimeInterval = 0.3 // 300ms continuous looking at screen
    
    public override init() {
        super.init()
        checkHardwareSupport()
    }
    
    // MARK: - Capability Check
    public func checkHardwareSupport() {
        isCameraAvailable = ARFaceTrackingConfiguration.isSupported
        let authStatus = AVCaptureDevice.authorizationStatus(for: .video)
        isPermissionGranted = (authStatus == .authorized)
    }
    
    // MARK: - Session Control
    
    /// Requests camera authorization if not already determined, then begins AR face tracking.
    public func startTracking() {
        guard ARFaceTrackingConfiguration.isSupported else {
            isCameraAvailable = false
            return
        }
        
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        switch status {
        case .authorized:
            isPermissionGranted = true
            beginARSession()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                DispatchQueue.main.async {
                    self?.isPermissionGranted = granted
                    if granted {
                        self?.beginARSession()
                    }
                }
            }
        case .denied, .restricted:
            isPermissionGranted = false
        @unknown default:
            break
        }
    }
    
    private func beginARSession() {
        guard ARFaceTrackingConfiguration.isSupported else { return }
        if arSession == nil {
            arSession = ARSession()
            arSession?.delegate = self
        }
        
        let config = ARFaceTrackingConfiguration()
        config.isLightEstimationEnabled = false
        arSession?.run(config, options: [.resetTracking, .removeExistingAnchors])
        isTracking = true
        awayDetectionStart = nil
        screenDetectionStart = nil
    }
    
    /// Stops the AR session and releases camera resources immediately.
    public func stopTracking() {
        arSession?.pause()
        isTracking = false
        isLookingAway = false
        isLookingAtScreen = false
        awayDetectionStart = nil
        screenDetectionStart = nil
    }
    
    // MARK: - ARSessionDelegate
    
    public func session(_ session: ARSession, didUpdate anchors: [ARAnchor]) {
        guard let faceAnchor = anchors.compactMap({ $0 as? ARFaceAnchor }).first else {
            // Face lost (e.g. user turned head completely away or stepped back)
            // If face is not in frame, they are considered looking away
            handleGazeEvaluation(lookingAwayRaw: true)
            return
        }
        
        // 1. Evaluate lookAtPoint (relative to face space)
        // [0, 0, 0] is center of eyes. When looking at screen, z is negative and x/y are small.
        let lookX = abs(faceAnchor.lookAtPoint.x)
        let lookY = abs(faceAnchor.lookAtPoint.y)
        let lookDist = sqrt(lookX * lookX + lookY * lookY)
        
        // 2. Evaluate head pose (transform matrix)
        // Up/down pitch and left/right yaw
        let transform = faceAnchor.transform
        let pitch = asin(-transform.columns.2.y) // Head tilt up/down
        let yaw = atan2(transform.columns.2.x, transform.columns.2.z) // Head turn left/right
        
        let headTurnedAway = abs(pitch) > 0.22 || abs(yaw) > 0.25
        let eyesAverted = lookDist > 0.12
        
        let isAway = headTurnedAway || eyesAverted
        handleGazeEvaluation(lookingAwayRaw: isAway)
    }
    
    private func handleGazeEvaluation(lookingAwayRaw: Bool) {
        let now = Date()
        
        if lookingAwayRaw {
            screenDetectionStart = nil
            if let start = awayDetectionStart {
                if now.timeIntervalSince(start) >= awayConfirmThreshold {
                    if !isLookingAway {
                        Task { @MainActor in
                            self.isLookingAway = true
                            self.isLookingAtScreen = false
                        }
                    }
                }
            } else {
                awayDetectionStart = now
            }
        } else {
            awayDetectionStart = nil
            if let start = screenDetectionStart {
                if now.timeIntervalSince(start) >= screenConfirmThreshold {
                    if !isLookingAtScreen {
                        Task { @MainActor in
                            self.isLookingAtScreen = true
                            self.isLookingAway = false
                        }
                    }
                }
            } else {
                screenDetectionStart = now
            }
        }
    }
}
