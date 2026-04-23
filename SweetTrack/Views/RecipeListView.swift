import SwiftUI
import SwiftData

struct RecipeListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Recipe.name, order: .forward) private var recipes: [Recipe]
    @Query private var profiles: [UserProfile]

    @State private var searchText = ""
    @State private var isEditorPresented = false
    @State private var recipeToEdit: Recipe?

    private var language: AppLanguage {
        profiles.first?.language ?? .ru
    }

    private func L(_ key: AppTextKey) -> String {
        AppText.text(key, language: language)
    }

    private var filtered: [Recipe] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if q.isEmpty { return recipes }
        return recipes.filter { $0.name.localizedCaseInsensitiveContains(q) }
    }

    var body: some View {
        NavigationStack {
            Group {
                if filtered.isEmpty {
                    ContentUnavailableView(
                        recipes.isEmpty ? L(.noRecipesYet) : L(.nothingFound),
                        systemImage: "heart.text.square",
                        description: Text(
                            recipes.isEmpty
                            ? L(.tapPlusAddFirstRecipe)
                            : L(.tryAnotherQuery)
                        )
                    )
                } else {
                    List {
                        Section {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(L(.myRecipes))
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.white.opacity(0.85))
                                Text("\(filtered.count)")
                                    .font(.title2.weight(.bold))
                                    .foregroundStyle(.white)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .appHeroStyle()
                        }
                        .listRowInsets(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))
                        .listRowBackground(Color.clear)

                        ForEach(filtered) { recipe in
                            Button {
                                recipeToEdit = recipe
                                isEditorPresented = true
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: "birthday.cake.fill")
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundStyle(AppTheme.accent)
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(recipe.name)
                                            .font(.headline)
                                            .foregroundStyle(AppTheme.textPrimary)
                                        Text("\(L(.base)): \(formatBase(recipe))")
                                            .font(.caption)
                                            .foregroundStyle(AppTheme.textSecondary)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.caption)
                                        .foregroundStyle(.tertiary)
                                }
                                .appCardStyle()
                            }
                            .buttonStyle(.plain)
                            .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                            .listRowBackground(Color.clear)
                        }
                        .onDelete(perform: deleteRecipes)
                    }
                    .scrollContentBackground(.hidden)
                    .listStyle(.plain)
                }
            }
            .navigationTitle(L(.myRecipes))
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: L(.searchByProduct))
            .toolbar {
                ToolbarItem(placement: .principal) {
                    AppScreenTitle(text: L(.myRecipes))
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        recipeToEdit = nil
                        isEditorPresented = true
                    } label: {
                        Label(L(.newRecipe), systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $isEditorPresented) {
                NavigationStack {
                    RecipeFormView(recipe: recipeToEdit)
                }
            }
            .background(AppTheme.softBackground.ignoresSafeArea())
        }
    }

    private func formatBase(_ recipe: Recipe) -> String {
        let u = recipe.baseUnitEnum
        let n = recipe.baseAmount
        let s = n == floor(n) ? String(format: "%.0f", n) : String(format: "%.1f", n)
        return "\(s) \(u.shortTitle(language: language))"
    }

    private func deleteRecipes(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(filtered[index])
        }
    }
}

#Preview {
    RecipeListView()
        .modelContainer(
            for: [Order.self, Recipe.self, RecipeIngredient.self, RecipeStep.self, UserProfile.self],
            inMemory: true
        )
}
