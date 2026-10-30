//
//  SettingsProfileBridge.swift
//  Lucid2.0
//
//  The storyboard Settings screens edit the local `User`, while onboarding stores
//  a `UserProfile`. This keeps the two in step: seed the User when Settings opens,
//  and write edits back to the profile (and Supabase) when they are saved.
//

import Foundation

@MainActor
enum SettingsProfileBridge {
    static func seedUser() {
        let service = SupabaseService.shared
        guard let profile = service.currentProfile ?? service.loadLocalProfile() else { return }

        let user = SwiftDataManager.shared.getOrCreateUser()
        user.name = profile.name
        user.email = profile.email
        user.leftEyePower = profile.leftEyePower
        user.rightEyePower = profile.rightEyePower
        user.previousConditions = profile.previousConditions
        try? SwiftDataManager.shared.context.save()
    }

    static func commit(_ user: User) async {
        let service = SupabaseService.shared
        var profile = service.currentProfile ?? service.loadLocalProfile() ?? UserProfile(email: user.email ?? "")
        profile.name = user.name
        profile.leftEyePower = user.leftEyePower
        profile.rightEyePower = user.rightEyePower
        profile.previousConditions = user.previousConditions
        profile.updatedAt = Date()

        if profile.email.isEmpty {
            service.saveLocalProfile(profile)
        } else {
            _ = await service.upsertProfile(profile)
        }
    }
}
