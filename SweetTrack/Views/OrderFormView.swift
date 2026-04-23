import SwiftUI
import SwiftData

struct OrderFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Query(sort: \Recipe.name, order: .forward) private var recipes: [Recipe]
    @Query private var profiles: [UserProfile]

    private let order: Order?

    @StateObject private var viewModel = OrderFormViewModel()

    private var language: AppLanguage {
        profiles.first?.language ?? .ru
    }

    private func L(_ key: AppTextKey) -> String {
        AppText.text(key, language: language)
    }

    init(order: Order?) {
        self.order = order
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                if let err = viewModel.saveError {
                    Text(localizedError(err))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.red)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .appCardStyle()
                }

                VStack(alignment: .leading, spacing: 12) {
                    sectionTitle(L(.clientAndOrder))
                    TextField(L(.name), text: $viewModel.clientName)
                    TextField(L(.phone), text: $viewModel.clientPhone)
                        .keyboardType(.phonePad)
                    Picker(L(.product), selection: $viewModel.recipeID) {
                        ForEach(recipes) { recipe in
                            Text(recipe.name).tag(Optional.some(recipe.id))
                        }
                    }
                    if viewModel.recipeID != nil {
                        HStack {
                            TextField(recipeUnitTitle + " " + L(.orderSuffix), text: $viewModel.recipeAmountText)
                                .keyboardType(.decimalPad)
                            Text(recipeUnitSuffix)
                                .foregroundStyle(.secondary)
                        }
                    } else if order != nil {
                        TextField(L(.productTypeHint), text: $viewModel.productType)
                        TextField(L(.weightOrQuantity), text: $viewModel.quantityOrWeight)
                    } else {
                        Text(L(.chooseRecipeFirst))
                            .font(.caption)
                            .foregroundStyle(AppTheme.textSecondary)
                    }
                    DatePicker(L(.deliveryDate), selection: $viewModel.deadline, displayedComponents: [.date, .hourAndMinute])
                }
                .appCardStyle()

                VStack(alignment: .leading, spacing: 12) {
                    sectionTitle(L(.finance))
                    TextField(L(.price), text: $viewModel.priceText)
                        .keyboardType(.decimalPad)
                    TextField(L(.cost), text: $viewModel.costText)
                        .keyboardType(.decimalPad)
                }
                .appCardStyle()

                VStack(alignment: .leading, spacing: 12) {
                    sectionTitle(L(.statusAndNotes))
                    Picker(L(.status), selection: $viewModel.status) {
                        ForEach(OrderStatus.allCases) { status in
                            Text(status.title(language: language)).tag(status)
                        }
                    }
                    TextField(L(.comment), text: $viewModel.notes, axis: .vertical)
                        .lineLimit(3...6)
                }
                .appCardStyle()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .background(AppTheme.softBackground.ignoresSafeArea())
        .navigationTitle(order == nil ? L(.newOrder) : L(.edit))
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button(L(.cancel)) {
                    dismiss()
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button(L(.save)) {
                    if viewModel.save(order: order, recipes: recipes, modelContext: modelContext, language: language) {
                        dismiss()
                    }
                }
                .disabled(!viewModel.isFormValid)
            }
        }
        .onAppear {
            viewModel.load(from: order)
            if order == nil, viewModel.recipeID == nil, let firstRecipe = recipes.first {
                viewModel.recipeID = firstRecipe.id
                if viewModel.recipeAmountText.isEmpty {
                    viewModel.recipeAmountText = "1"
                }
            }
        }
        .onChange(of: recipes.count) { _, _ in
            if order == nil, viewModel.recipeID == nil, let firstRecipe = recipes.first {
                viewModel.recipeID = firstRecipe.id
                if viewModel.recipeAmountText.isEmpty {
                    viewModel.recipeAmountText = "1"
                }
            }
        }
    }

    private func sectionTitle(_ value: String) -> some View {
        Text(value)
            .font(.caption.weight(.semibold))
            .foregroundStyle(AppTheme.textSecondary)
            .textCase(.uppercase)
    }

    private var selectedRecipe: Recipe? {
        recipes.first { $0.id == viewModel.recipeID }
    }

    private var recipeUnitSuffix: String {
        selectedRecipe.map { $0.baseUnitEnum.shortTitle(language: language) } ?? ""
    }

    private var recipeUnitTitle: String {
        guard let r = selectedRecipe else { return L(.quantity) }
        return r.baseUnitEnum == .grams ? L(.weight) : L(.qty)
    }

    private func localizedError(_ value: String) -> String {
        switch value {
        case "invalid_price":
            return L(.invalidPrice)
        case "recipe_required":
            return L(.chooseRecipeFirst)
        default:
            return value
        }
    }
}

#Preview {
    NavigationStack {
        OrderFormView(order: nil)
    }
    .modelContainer(
        for: [Order.self, Recipe.self, RecipeIngredient.self, RecipeStep.self, UserProfile.self],
        inMemory: true
    )
}
