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

    var body: some View {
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
        .tint(AppTheme.accent)
    }
}
