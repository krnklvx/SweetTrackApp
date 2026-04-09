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
                systemImage: "lightbulb.2",
                description: Text(L(.ideasFeedSoon))
            )
            .navigationTitle(L(.ideas))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(AppTheme.softBackground)
        }
    }
}
