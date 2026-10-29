//
//  SupabaseService.swift
//  Lucid2.0
//
//  Created by Antigravity on 21/09/26.
//

import Foundation
import Combine

@MainActor
public final class SupabaseService: ObservableObject {
    public static let shared = SupabaseService()

    private let baseURL = URL(string: "https://yqspunzsrmdaocqnlaba.supabase.co")!
    private let apiKey = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inlxc3B1bnpzcm1kYW9jcW5sYWJhIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODk5NTY1OTksImV4cCI6MjEwNTUzMjU5OX0.vAN10z0WHdavVCI1uzHXDitKu7kzXPvwVHbTEFIO4vE"
    private let localProfileKey = "lucid_current_user_profile"

    @Published public var currentProfile: UserProfile?

    public init() {
        self.currentProfile = loadLocalProfile()
    }

    // MARK: - Check User Exists by Email
    public func checkUserExists(email: String) async -> Bool {
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !cleanEmail.isEmpty else { return false }

        guard let encodedEmail = cleanEmail.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "\(baseURL)/rest/v1/users?email=eq.\(encodedEmail)&select=id") else {
            return false
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(apiKey, forHTTPHeaderField: "apikey")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
                return false
            }
            if let json = try JSONSerialization.jsonObject(with: data) as? [[String: Any]], !json.isEmpty {
                return true
            }
            return false
        } catch {
            print("[SupabaseService] checkUserExists error: \(error)")
            return false
        }
    }

    // MARK: - Verify Password
    public func verifyPassword(email: String, password: String) async -> Bool {
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !cleanEmail.isEmpty, !password.isEmpty else { return false }

        guard let encodedEmail = cleanEmail.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "\(baseURL)/rest/v1/users?email=eq.\(encodedEmail)&select=password") else {
            return false
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(apiKey, forHTTPHeaderField: "apikey")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
                return false
            }
            if let json = try JSONSerialization.jsonObject(with: data) as? [[String: Any]],
               let record = json.first,
               let storedPass = record["password"] as? String {
                return storedPass == password
            }
            return false
        } catch {
            print("[SupabaseService] verifyPassword error: \(error)")
            return false
        }
    }

    // MARK: - Upsert Profile
    public func upsertProfile(_ profile: UserProfile, password: String? = nil) async -> Bool {
        let cleanEmail = profile.email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard let url = URL(string: "\(baseURL)/rest/v1/users") else { return false }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "apikey")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("resolution=merge-duplicates", forHTTPHeaderField: "Prefer")

        var body: [String: Any] = [
            "id": profile.id.uuidString,
            "name": profile.name,
            "email": cleanEmail,
            "left_eye_power": profile.leftEyePower,
            "right_eye_power": profile.rightEyePower,
            "previous_conditions": profile.previousConditions,
            "screen_time_hours": "\(Int(profile.estimatedDailyScreenTimeHours)) hrs",
            "screen_time_numeric": profile.estimatedDailyScreenTimeHours,
            "device_activity_actual_hours": profile.actualDailyScreenTimeHours ?? NSNull(),
            "primary_activity": profile.primaryActivity,
            "peak_fatigue_time": profile.peakFatigueTime,
            "plan_summary": [
                "recommended_exercises": profile.recommendedExerciseIds,
                "baseline_rest_score": profile.baselineRestScore
            ],
            "updated_at": ISO8601DateFormatter().string(from: Date())
        ]

        if let password, !password.isEmpty {
            body["password"] = password
        }

        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
            let (_, response) = try await URLSession.shared.data(for: request)
            if let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) {
                print("[SupabaseService] Successfully synced profile to Supabase")
                saveLocalProfile(profile)
                return true
            } else {
                print("[SupabaseService] Upsert failed with status: \((response as? HTTPURLResponse)?.statusCode ?? -1)")
                saveLocalProfile(profile)
                return false
            }
        } catch {
            print("[SupabaseService] Network upsert error: \(error). Saved locally.")
            saveLocalProfile(profile)
            return false
        }
    }

    // MARK: - Fetch Profile by Email
    public func fetchProfile(byEmail email: String) async -> UserProfile? {
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !cleanEmail.isEmpty,
              let encodedEmail = cleanEmail.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "\(baseURL)/rest/v1/users?email=eq.\(encodedEmail)&select=*") else {
            return nil
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(apiKey, forHTTPHeaderField: "apikey")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode),
                  let json = try JSONSerialization.jsonObject(with: data) as? [[String: Any]],
                  let record = json.first else {
                return nil
            }

            let id = (record["id"] as? String).flatMap(UUID.init) ?? UUID()
            let name = record["name"] as? String ?? ""
            let leftPower = (record["left_eye_power"] as? NSNumber)?.doubleValue ?? 0.0
            let rightPower = (record["right_eye_power"] as? NSNumber)?.doubleValue ?? 0.0
            let conditions = record["previous_conditions"] as? [String] ?? []
            let screenHours = (record["screen_time_numeric"] as? NSNumber)?.doubleValue ?? 6.0
            let actualHours = (record["device_activity_actual_hours"] as? NSNumber)?.doubleValue.nilIfNonPositive // legacy rows stored 0.0 for "unknown"
            let activity = record["primary_activity"] as? String ?? "General / Multitasking"
            let peakTime = record["peak_fatigue_time"] as? String ?? "Evening (after 7 PM)"

            var recs: [String] = []
            var baselineScore = 70
            if let planSummary = record["plan_summary"] as? [String: Any] {
                recs = planSummary["recommended_exercises"] as? [String] ?? []
                baselineScore = planSummary["baseline_rest_score"] as? Int ?? 70
            }

            let profile = UserProfile(
                id: id,
                name: name,
                email: cleanEmail,
                leftEyePower: leftPower,
                rightEyePower: rightPower,
                hasGlassesOrContacts: abs(leftPower) > 0.1 || abs(rightPower) > 0.1,
                previousConditions: conditions,
                estimatedDailyScreenTimeHours: screenHours,
                actualDailyScreenTimeHours: actualHours,
                primaryActivity: activity,
                peakFatigueTime: peakTime,
                recommendedExerciseIds: recs,
                baselineRestScore: baselineScore
            )
            saveLocalProfile(profile)
            return profile
        } catch {
            print("[SupabaseService] fetchProfile error: \(error)")
            return nil
        }
    }

    // MARK: - Local Storage
    public func saveLocalProfile(_ profile: UserProfile) {
        if let data = try? JSONEncoder().encode(profile) {
            UserDefaults.standard.set(data, forKey: localProfileKey)
        }
        self.currentProfile = profile
    }

    public func loadLocalProfile() -> UserProfile? {
        guard let data = UserDefaults.standard.data(forKey: localProfileKey),
              let profile = try? JSONDecoder().decode(UserProfile.self, from: data) else {
            return nil
        }
        return profile
    }
}

private extension Double {
    var nilIfNonPositive: Double? { self > 0 ? self : nil }
}
