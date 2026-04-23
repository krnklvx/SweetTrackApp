import SwiftUI
import SwiftData

struct IdeasPlaceholderView: View {
    @Query private var profiles: [UserProfile]

    private var language: AppLanguage {
        profiles.first?.language ?? .ru
    }

    private func L(_ key: AppTextKey) -> String {
        AppText.text(key, language: language)
    }

    var body: some View {
        NavigationStack {
            ContentUnavailableView(
                L(.ideas),
                systemImage: "lightbulb.slash",
                description: Text(L(.ideasCouldNotLoad))
            )
            .navigationTitle(L(.ideas))
            .navigationBarTitleDisplayMode(.inline)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(AppTheme.softBackground.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .principal) {
                    AppScreenTitle(text: L(.ideas))
                }
            }
        }
    }
}

#Preview {
    IdeasPlaceholderView()
        .modelContainer(
            for: [Order.self, Recipe.self, RecipeIngredient.self, RecipeStep.self, UserProfile.self],
            inMemory: true
        )
}
