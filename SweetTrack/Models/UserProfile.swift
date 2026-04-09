import Foundation
import SwiftData

enum AppLanguage: String, Codable, CaseIterable, Identifiable {
    case ru
    case en

    var id: String { rawValue }

    var title: String {
        switch self {
        case .ru: return "Русский"
        case .en: return "English"
        }
    }
}

@Model
final class UserProfile {
    @Attribute(.unique) var id: UUID
    var firstName: String
    var lastName: String
    var city: String
    var experienceYears: Int
    var languageRaw: String
    var photoData: Data?
    var isLoggedIn: Bool

    init(
        id: UUID = UUID(),
        firstName: String = "",
        lastName: String = "",
        city: String = "",
        experienceYears: Int = 0,
        language: AppLanguage = .ru,
        photoData: Data? = nil,
        isLoggedIn: Bool = false
    ) {
        self.id = id
        self.firstName = firstName
        self.lastName = lastName
        self.city = city
        self.experienceYears = experienceYears
        self.languageRaw = language.rawValue
        self.photoData = photoData
        self.isLoggedIn = isLoggedIn
    }

    var language: AppLanguage {
        get { AppLanguage(rawValue: languageRaw) ?? .ru }
        set { languageRaw = newValue.rawValue }
    }
}
