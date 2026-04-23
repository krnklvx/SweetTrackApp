import SwiftUI
import SwiftData

private struct IngredientDraft: Identifiable {
    let id = UUID()
    var name: String
    var amount: String
    var unit: String
}

struct RecipeFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var profiles: [UserProfile]

    let recipe: Recipe?

    @State private var name = ""
    @State private var baseUnit: RecipeBaseUnit = .grams
    @State private var baseAmountText = "1000"
    @State private var ingredientRows: [IngredientDraft] = []
    @State private var stepLines: [String] = [""]

    private var language: AppLanguage {
        profiles.first?.language ?? .ru
    }

    private func L(_ key: AppTextKey) -> String {
        AppText.text(key, language: language)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 12) {
                    sectionTitle(L(.productSection))
                    TextField(L(.title), text: $name)
                    Picker(L(.recipeUnit), selection: $baseUnit) {
                        ForEach(RecipeBaseUnit.allCases) { u in
                            Text(u.title(language: language)).tag(u)
                        }
                    }
                    TextField(baseUnit == .grams ? L(.baseGramsAmount) : L(.basePiecesAmount), text: $baseAmountText)
                        .keyboardType(.decimalPad)
                }
                .appCardStyle()

                VStack(alignment: .leading, spacing: 12) {
                    sectionTitle(L(.ingredients))
                    ForEach(Array(ingredientRows.indices), id: \.self) { index in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                TextField(L(.title), text: $ingredientRows[index].name)
                                if ingredientRows.count > 1 {
                                    Button(role: .destructive) {
                                        ingredientRows.remove(at: index)
                                    } label: {
                                        Image(systemName: "trash")
                                    }
                                    .buttonStyle(.borderless)
                                }
                            }
                            HStack {
                                TextField(L(.qty), text: $ingredientRows[index].amount)
                                    .keyboardType(.decimalPad)
                                Picker(L(.unitShort), selection: unitBinding(for: index)) {
                                    ForEach(unitOptions, id: \.self) { unit in
                                        Text(unit).tag(unit)
                                    }
                                }
                                .pickerStyle(.menu)
                            }
                        }
                        .padding(.vertical, 4)
                    }

                    Button {
                        ingredientRows.append(IngredientDraft(name: "", amount: "", unit: baseUnit.shortTitle(language: language)))
                    } label: {
                        Label(L(.addIngredient), systemImage: "plus.circle.fill")
                    }
                }
                .appCardStyle()

                VStack(alignment: .leading, spacing: 12) {
                    sectionTitle(L(.preparationSteps))
                    ForEach(stepLines.indices, id: \.self) { i in
                        HStack {
                            TextField("\(L(.step)) \(i + 1)", text: Binding(
                                get: { stepLines[i] },
                                set: { stepLines[i] = $0 }
                            ))
                            if stepLines.count > 1 {
                                Button(role: .destructive) {
                                    stepLines.remove(at: i)
                                } label: {
                                    Image(systemName: "trash")
                                }
                                .buttonStyle(.borderless)
                            }
                        }
                    }

                    Button {
                        stepLines.append("")
                    } label: {
                        Label(L(.addStep), systemImage: "plus.circle")
                    }
                }
                .appCardStyle()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .background(AppTheme.softBackground.ignoresSafeArea())
        .navigationTitle(recipe == nil ? L(.newRecipe) : L(.recipeTitle))
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button(L(.close)) { dismiss() }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button(L(.save)) { save() }
                    .disabled(!canSave)
            }
        }
        .onAppear(perform: loadIfEditing)
    }

    private func sectionTitle(_ value: String) -> some View {
        Text(value)
            .font(.caption.weight(.semibold))
            .foregroundStyle(AppTheme.textSecondary)
            .textCase(.uppercase)
    }

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        Double(baseAmountText.replacingOccurrences(of: ",", with: ".")) != nil
    }

    private func loadIfEditing() {
        guard let recipe else {
            if ingredientRows.isEmpty {
                ingredientRows = [IngredientDraft(name: "", amount: "", unit: RecipeBaseUnit.grams.shortTitle(language: language))]
            }
            return
        }
        name = recipe.name
        baseUnit = recipe.baseUnitEnum
        baseAmountText = formatNumber(recipe.baseAmount)
        ingredientRows = recipe.ingredients
            .sorted { $0.sortIndex < $1.sortIndex }
            .map { IngredientDraft(name: $0.name, amount: formatNumber($0.amount), unit: $0.unit) }
        let steps = recipe.steps.sorted { $0.sortIndex < $1.sortIndex }.map(\.text)
        stepLines = steps.isEmpty ? [""] : steps
    }

    private func formatNumber(_ x: Double) -> String {
        x == floor(x) ? String(format: "%.0f", x) : String(format: "%.2f", x)
    }

    private func save() {
        let base = Double(baseAmountText.replacingOccurrences(of: ",", with: ".")) ?? 1
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)

        let target: Recipe
        if let recipe {
            target = recipe
            target.name = trimmedName
            target.baseUnitRaw = baseUnit.rawValue
            target.baseAmount = base
        } else {
            let newRecipe = Recipe(name: trimmedName, baseUnit: baseUnit, baseAmount: base)
            modelContext.insert(newRecipe)
            target = newRecipe
        }

        for ing in target.ingredients {
            modelContext.delete(ing)
        }
        for st in target.steps {
            modelContext.delete(st)
        }

        var sortI = 0
        for row in ingredientRows {
            let trimmed = row.name.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { continue }
            let amt = Double(row.amount.replacingOccurrences(of: ",", with: ".")) ?? 0
            let unit = row.unit.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                ? baseUnit.shortTitle(language: language)
                : row.unit
            let ing = RecipeIngredient(name: trimmed, amount: amt, unit: unit, sortIndex: sortI, recipe: target)
            modelContext.insert(ing)
            sortI += 1
        }

        let stepsToSave = stepLines.enumerated().filter { !$0.element.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        for (i, text) in stepsToSave {
            let st = RecipeStep(
                text: text.trimmingCharacters(in: .whitespacesAndNewlines),
                sortIndex: i,
                recipe: target
            )
            modelContext.insert(st)
        }

        dismiss()
    }

    private var unitOptions: [String] {
        RecipeBaseUnit.allCases.map { $0.shortTitle(language: language) }
    }

    private func unitBinding(for index: Int) -> Binding<String> {
        Binding(
            get: {
                let value = ingredientRows[index].unit
                return unitOptions.contains(value) ? value : baseUnit.shortTitle(language: language)
            },
            set: { ingredientRows[index].unit = $0 }
        )
    }
}

#Preview {
    NavigationStack {
        RecipeFormView(recipe: nil)
    }
    .modelContainer(
        for: [Order.self, Recipe.self, RecipeIngredient.self, RecipeStep.self, UserProfile.self],
        inMemory: true
    )
}
