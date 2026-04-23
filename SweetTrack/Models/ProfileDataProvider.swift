//
//  ProfileDataProvider.swift
//  SweetTrack
//
//  Created by krnklvx on 23.04.2026.
//


import Foundation
import SwiftData

final class ProfileDataProvider {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func ensureProfile() -> UserProfile {
        guard let all = fetchProfiles() else { return createProfile() }
        if let first = all.first {
            for extra in all.dropFirst() {
                modelContext.delete(extra)
            }
            _ = persist()
            return first
        }
        return createProfile()
    }

    func updateProfile(
        profile: UserProfile,
        firstName: String,
        lastName: String,
        city: String,
        experienceYears: Int,
        language: AppLanguage,
        photoData: Data?
    ) {
        profile.firstName = firstName.trimmingCharacters(in: .whitespacesAndNewlines)
        profile.lastName = lastName.trimmingCharacters(in: .whitespacesAndNewlines)
        profile.city = city.trimmingCharacters(in: .whitespacesAndNewlines)
        profile.experienceYears = experienceYears
        profile.language = language
        profile.photoData = photoData
        _ = persist()
    }

    private func fetchProfiles() -> [UserProfile]? {
        let descriptor = FetchDescriptor<UserProfile>(sortBy: [SortDescriptor(\.id, order: .forward)])
        return try? modelContext.fetch(descriptor)
    }

    private func createProfile() -> UserProfile {
        let profile = UserProfile()
        modelContext.insert(profile)
        _ = persist()
        return profile
    }

    private func persist() -> Bool {
        do {
            try modelContext.save()
            return true
        } catch {
            return false
        }
    }
}