import Foundation

enum RecipeBaseUnit: String, Codable, CaseIterable, Identifiable {
    case grams
    case pieces

    var id: String { rawValue }

    var shortTitle: String {
        switch self {
        case .grams: return "г"
        case .pieces: return "шт"
        }
    }

    func title(language: AppLanguage) -> String {
        switch (self, language) {
        case (.grams, .ru): return "Граммы"
        case (.grams, .en): return "Grams"
        case (.pieces, .ru): return "Штуки"
        case (.pieces, .en): return "Pieces"
        }
    }
}
