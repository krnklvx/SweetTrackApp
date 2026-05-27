import SwiftUI
import SwiftData

struct IdeasView: View {
    @Query private var profiles: [UserProfile]
    @State private var meals: [MealIdea] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    private var language: AppLanguage {
        profiles.first?.language ?? .ru
    }

    private func L(_ key: AppTextKey) -> String {
        AppText.text(key, language: language)
    }

    var body: some View {
        NavigationStack {
            Group {
                if isLoading && meals.isEmpty {
                    ProgressView(L(.loading))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let errorMessage, meals.isEmpty {
                    ContentUnavailableView(
                        L(.ideas),
                        systemImage: "wifi.exclamationmark",
                        description: Text(errorMessage)
                    )
                } else if meals.isEmpty {
                    ContentUnavailableView(
                        L(.noIdeasFound),
                        systemImage: "magnifyingglass",
                        description: Text(L(.retry))
                    )
                } else {
                    List(meals) { meal in
                        HStack(spacing: 12) {
                            MealThumbnail(url: meal.thumbURL)
                            VStack(alignment: .leading, spacing: 6) {
                                Text(meal.name)
                                    .font(.headline)
                                    .foregroundStyle(AppTheme.textPrimary)
                                if let category = meal.category, !category.isEmpty {
                                    Text(category)
                                        .font(.caption)
                                        .foregroundStyle(AppTheme.textSecondary)
                                }
                            }
                            Spacer()
                        }
                        .appCardStyle()
                        .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                        .listRowBackground(Color.clear)
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle(L(.ideas))
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                let cached = MealIdeasCache.load()
                if meals.isEmpty, !cached.isEmpty { meals = cached }
                Task { await refreshIdeas(shuffle: false) }
            }
            .refreshable { await refreshIdeas(shuffle: true) }
            .background(AppTheme.softBackground.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .principal) {
                    AppScreenTitle(text: L(.ideas))
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L(.retry)) { Task { await refreshIdeas(shuffle: true) } }
                }
            }
        }
    }

    @MainActor
    private func refreshIdeas(shuffle: Bool) async {
        let before = meals
        isLoading = true
        defer { isLoading = false }
        do {
            let fetched = try await MealIdeasAPI.fetchIdeas()
            let loaded: [MealIdea]
            if fetched.isEmpty {
                loaded = before.isEmpty ? MealIdeasCache.load() : before
            } else {
                loaded = shuffle ? fetched.shuffled() : fetched
            }
            meals = loaded
            errorMessage = nil
            if !fetched.isEmpty, !loaded.isEmpty { MealIdeasCache.save(loaded) }
        } catch {
            meals = before.isEmpty ? MealIdeasCache.load() : before
            errorMessage = meals.isEmpty ? L(.ideasCouldNotLoad) : nil
        }
    }
}

private struct MealThumbnail: View {
    let url: URL?

    private var photoPlaceholder: some View {
        Image(systemName: "photo")
            .font(.title3)
            .foregroundStyle(AppTheme.textSecondary)
    }

    var body: some View {
        Group {
            if let url {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    case .failure:
                        photoPlaceholder
                    case .empty:
                        ProgressView()
                    @unknown default:
                        EmptyView()
                    }
                }
            } else {
                photoPlaceholder
            }
        }
        .frame(width: 72, height: 72)
        .background(Color.white.opacity(0.8))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

private struct MealIdea: Identifiable {
    let id: String
    let name: String
    let thumbURL: URL?
    let category: String?
}

private struct CachedMealLine: Codable {
    let id: String
    let name: String
    let category: String?
}

private enum MealIdeasCache {
    private static var fileURL: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appending(component: "meal_ideas_cache.json", directoryHint: .notDirectory)
    }

    static func load() -> [MealIdea] {
        guard let data = try? Data(contentsOf: fileURL),
              let lines = try? JSONDecoder().decode([CachedMealLine].self, from: data),
              !lines.isEmpty else { return [] }
        return lines.map { MealIdea(id: $0.id, name: $0.name, thumbURL: nil, category: $0.category) }
    }

    static func save(_ list: [MealIdea]) {
        guard !list.isEmpty else { return }
        let lines = list.map { CachedMealLine(id: $0.id, name: $0.name, category: $0.category) }
        guard let data = try? JSONEncoder().encode(lines) else { return }
        let dir = fileURL.deletingLastPathComponent()
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        try? data.write(to: fileURL, options: .atomic)
    }
}

private enum MealIdeasAPI {
    private struct MealItem: Decodable {
        let idMeal: String
        let strMeal: String
        let strCategory: String?
        let strMealThumb: String?
    }

    private struct MealSearchResponse: Decodable {
        let meals: [MealItem]?
    }

    private static let endpoint = URL(string: "https://www.themealdb.com/api/json/v1/1/filter.php?c=Dessert")!

    static func fetchIdeas() async throws -> [MealIdea] {
        var request = URLRequest(url: endpoint)
        request.timeoutInterval = 12
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        let decoded = try JSONDecoder().decode(MealSearchResponse.self, from: data)
        return (decoded.meals ?? []).map {
            MealIdea(
                id: $0.idMeal,
                name: $0.strMeal,
                thumbURL: URL(string: $0.strMealThumb ?? ""),
                category: $0.strCategory
            )
        }
    }
}

#Preview {
    IdeasView()
        .modelContainer(
            for: [Order.self, Recipe.self, RecipeIngredient.self, RecipeStep.self, UserProfile.self],
            inMemory: true
        )
}
