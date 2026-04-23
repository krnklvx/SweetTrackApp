enum RecipeBaseUnit: String, Codable, CaseIterable, Identifiable {
    case grams
    case pieces

    var id: String { rawValue }

    func shortTitle(language: AppLanguage) -> String {
        switch (self, language) {
        case (.grams, .ru): return "г"
        case (.grams, .en): return "g"
        case (.pieces, .ru): return "шт"
        case (.pieces, .en): return "pcs"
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
