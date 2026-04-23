import SwiftUI
import SwiftData

struct ContentView: View {
    @Query private var profiles: [UserProfile]

    private var language: AppLanguage {
        profiles.first?.language ?? .ru
    }

    private func L(_ key: AppTextKey) -> String {
        AppText.text(key, language: language)
    }

    private var locale: Locale {
        Locale(identifier: language == .ru ? "ru_RU" : "en_US")
    }

    var body: some View {
        ZStack {
            AppTheme.appGradient
                .ignoresSafeArea()

            TabView {
                OrderListView()
                    .tabItem {
                        Label(L(.ordersTab), systemImage: "list.bullet.rectangle")
                    }

                RecipeListView()
                    .tabItem {
                        Label(L(.myRecipesTab), systemImage: "heart.fill")
                    }

                ProfilePlaceholderView()
                    .tabItem {
                        Label(L(.profileTab), systemImage: "person.crop.circle")
                    }

                IdeasPlaceholderView()
                    .tabItem {
                        Label(L(.ideasTab), systemImage: "lightbulb.fill")
                    }
            }
        }
        .tint(AppTheme.accentSecondary)
        .environment(\.locale, locale)
    }
}

#Preview {
    ContentView()
        .modelContainer(
            for: [Order.self, Recipe.self, RecipeIngredient.self, RecipeStep.self, UserProfile.self],
            inMemory: true
        )
}
