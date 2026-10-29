//
//  EyeShieldService.swift
//  Lucid2.0
//
//  Created by Antigravity on 14/10/26.
//

import Foundation
import SwiftUI
import UserNotifications
import Observation
import ActivityKit

/// The central coordinator and persistence service for 20-20-20 Eye Shield breaks.
/// Manages the 20-minute cycle, break sessions, notifications, daily goal tracking,
/// and awards points to LucidScoreEngine.
@Observable
public final class EyeShieldService: @unchecked Sendable {
    public static let shared = EyeShieldService()
    
    // MARK: - Constants & Keys
    public static let defaultIntervalSeconds: TimeInterval = 20 * 60 // 20 minutes
    public static let minBreakDuration: Int = 20
    public static let maxBreakDuration: Int = 60
    public static let defaultDailyGoal: Int = 6
    
    private let intervalKey = "lucid_eyeshield_interval"
    private let durationKey = "lucid_eyeshield_duration"
    private let dailyGoalKey = "lucid_eyeshield_daily_goal"
    private let gazeEnabledKey = "lucid_eyeshield_gaze_enabled"
    private let soundEnabledKey = "lucid_eyeshield_sound_enabled"
    private let hapticsEnabledKey = "lucid_eyeshield_haptics_enabled"
    private let isShieldActiveKey = "lucid_eyeshield_is_active"
    private let todayDateKey = "lucid_eyeshield_today_date"
    private let completedTodayKey = "lucid_eyeshield_completed_today"
    
    // MARK: - User Settings
    public var isShieldActive: Bool = true {
        didSet {
            UserDefaults.standard.set(isShieldActive, forKey: isShieldActiveKey)
            if isShieldActive {
                startCycleTimer()
            } else {
                stopCycleTimer()
            }
        }
    }
    
    public var breakDurationSeconds: Int = 20 {
        didSet {
            UserDefaults.standard.set(breakDurationSeconds, forKey: durationKey)
        }
    }
    
    public var dailyGoal: Int = 6 {
        didSet {
            UserDefaults.standard.set(dailyGoal, forKey: dailyGoalKey)
        }
    }
    
    public var isGazeVerificationEnabled: Bool = true {
        didSet {
            UserDefaults.standard.set(isGazeVerificationEnabled, forKey: gazeEnabledKey)
        }
    }
    
    public var isSoundEnabled: Bool = true {
        didSet {
            UserDefaults.standard.set(isSoundEnabled, forKey: soundEnabledKey)
        }
    }
    
    public var isHapticsEnabled: Bool = true {
        didSet {
            UserDefaults.standard.set(isHapticsEnabled, forKey: hapticsEnabledKey)
            Task { @MainActor in
                MandalaHapticEngine.shared.isEnabled = self.isHapticsEnabled
            }
        }
    }
    
    // MARK: - Runtime State
    public var timeUntilNextBreak: TimeInterval = 20 * 60
    public var isBreakActive: Bool = false
    public var completedBreaksToday: Int = 0
    public var lastBreakCompletedDate: Date? = nil
    
    // MARK: - Internal Timer
    private var cycleTimer: Timer?
    
    // MARK: - Initialization
    private init() {
        loadSettings()
        checkAndResetDailyProgress()
        if isShieldActive {
            startCycleTimer()
        }
    }
    
    // MARK: - Settings Persistence
    private func loadSettings() {
        let defaults = UserDefaults.standard
        if defaults.object(forKey: isShieldActiveKey) != nil {
            self.isShieldActive = defaults.bool(forKey: isShieldActiveKey)
        }
        
        let storedDuration = defaults.integer(forKey: durationKey)
        if storedDuration >= Self.minBreakDuration && storedDuration <= Self.maxBreakDuration {
            self.breakDurationSeconds = storedDuration
        } else {
            self.breakDurationSeconds = 20
        }
        
        let storedGoal = defaults.integer(forKey: dailyGoalKey)
        if storedGoal > 0 {
            self.dailyGoal = storedGoal
        } else {
            self.dailyGoal = Self.defaultDailyGoal
        }
        
        if defaults.object(forKey: gazeEnabledKey) != nil {
            self.isGazeVerificationEnabled = defaults.bool(forKey: gazeEnabledKey)
        }
        if defaults.object(forKey: soundEnabledKey) != nil {
            self.isSoundEnabled = defaults.bool(forKey: soundEnabledKey)
        }
        if defaults.object(forKey: hapticsEnabledKey) != nil {
            self.isHapticsEnabled = defaults.bool(forKey: hapticsEnabledKey)
        }
        
        self.completedBreaksToday = defaults.integer(forKey: completedTodayKey)
    }
    
    // MARK: - Daily Reset Check
    public func checkAndResetDailyProgress() {
        let calendar = Calendar.current
        let todayString = calendar.startOfDay(for: Date()).description
        let storedDateString = UserDefaults.standard.string(forKey: todayDateKey)
        
        if storedDateString != todayString {
            // New day
            self.completedBreaksToday = 0
            UserDefaults.standard.set(0, forKey: completedTodayKey)
            UserDefaults.standard.set(todayString, forKey: todayDateKey)
        }
    }
    
    // MARK: - Timer Management
    
    public func startCycleTimer() {
        stopCycleTimer()
        guard isShieldActive else { return }
        
        timeUntilNextBreak = Self.defaultIntervalSeconds
        scheduleUpcomingNotification(inSeconds: timeUntilNextBreak)
        
        cycleTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            Task { @MainActor in
                if self.timeUntilNextBreak > 1.0 {
                    self.timeUntilNextBreak -= 1.0
                } else {
                    self.timeUntilNextBreak = 0.0
                    self.triggerBreak()
                }
            }
        }
    }
    
    public func stopCycleTimer() {
        cycleTimer?.invalidate()
        cycleTimer = nil
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["lucid_20_20_20_reminder"])
    }
    
    public func resetTimer() {
        timeUntilNextBreak = Self.defaultIntervalSeconds
        scheduleUpcomingNotification(inSeconds: timeUntilNextBreak)
    }
    
    // MARK: - Break Triggering & Session Control
    private var liveActivity: Activity<EyeShieldAttributes>?
    
    public func triggerBreak() {
        stopCycleTimer()
        isBreakActive = true
        startLiveActivity()
    }
    
    public func recordBreakCompleted(cameraVerified: Bool) {
        endLiveActivity()
        checkAndResetDailyProgress()
        completedBreaksToday += 1
        UserDefaults.standard.set(completedBreaksToday, forKey: completedTodayKey)
        lastBreakCompletedDate = Date()
        
        // Award Lucid Score points
        // Base +2 for completing break, +1 camera bonus
        var pointsEarned = 2
        if cameraVerified {
            pointsEarned += 1
        }
        
        // Perfect Day bonus if goal reached exactly
        if completedBreaksToday == dailyGoal {
            pointsEarned += 5
        }
        
        let currentRest = LucidScoreEngine.shared.restScore
        LucidScoreEngine.shared.updateRestScore(min(100, currentRest + pointsEarned))
        
        // Restart 20-minute cycle
        isBreakActive = false
        startCycleTimer()
    }
    
    public func recordBreakSkipped() {
        endLiveActivity()
        Task { @MainActor in
            MandalaHapticEngine.shared.skipped()
        }
        isBreakActive = false
        // Reset timer back to 20 minutes
        startCycleTimer()
    }
    
    // MARK: - ActivityKit Live Activity Lifecycle
    
    public func startLiveActivity() {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        
        let attributes = EyeShieldAttributes(sessionTitle: "20-20-20 Eye Shield")
        let state = EyeShieldAttributes.ContentState(
            breakEndTime: Date().addingTimeInterval(TimeInterval(breakDurationSeconds)),
            isBreakActive: true,
            totalSeconds: breakDurationSeconds,
            secondsRemaining: breakDurationSeconds,
            isCameraVerified: false,
            breakCountToday: completedBreaksToday,
            statusMessage: "Look 20 feet away into distance"
        )
        
        do {
            liveActivity = try Activity.request(
                attributes: attributes,
                content: .init(state: state, staleDate: nil),
                pushType: nil
            )
        } catch {
            print("[EyeShieldService] Live Activity request error: \(error)")
        }
    }
    
    public func updateLiveActivity(secondsRemaining: Int, isCameraVerified: Bool, message: String) {
        guard let activity = liveActivity else { return }
        let updatedState = EyeShieldAttributes.ContentState(
            breakEndTime: Date().addingTimeInterval(TimeInterval(secondsRemaining)),
            isBreakActive: true,
            totalSeconds: breakDurationSeconds,
            secondsRemaining: secondsRemaining,
            isCameraVerified: isCameraVerified,
            breakCountToday: completedBreaksToday,
            statusMessage: message
        )
        Task {
            await activity.update(.init(state: updatedState, staleDate: nil))
        }
    }
    
    public func endLiveActivity() {
        guard let activity = liveActivity else { return }
        Task {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
        liveActivity = nil
    }
    
    // MARK: - Notifications
    private func scheduleUpcomingNotification(inSeconds: TimeInterval) {
        guard inSeconds > 5 else { return }
        
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["lucid_20_20_20_reminder"])
        
        let content = UNMutableNotificationContent()
        content.title = "20-20-20 Eye Break"
        content.body = "Look 20 feet away for \(breakDurationSeconds) seconds to relax your eye muscles."
        if isSoundEnabled {
            content.sound = .default
        }
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: inSeconds, repeats: false)
        let request = UNNotificationRequest(identifier: "lucid_20_20_20_reminder", content: content, trigger: trigger)
        
        center.add(request) { error in
            if let error = error {
                print("[EyeShieldService] Failed to schedule notification: \(error)")
            }
        }
    }
    
    // MARK: - Formatted Helpers
    public var formattedTimeRemaining: String {
        let total = Int(timeUntilNextBreak)
        let mins = total / 60
        let secs = total % 60
        return String(format: "%02d:%02d", mins, secs)
    }
}
