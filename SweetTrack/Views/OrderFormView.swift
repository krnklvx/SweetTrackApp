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
        Form {
            if let err = viewModel.saveError {
                Section {
                    Text(localizedError(err))
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            }

            Section(L(.clientAndOrder)) {
                TextField(L(.name), text: $viewModel.clientName)

                Picker(L(.product), selection: $viewModel.recipeID) {
                    Text(L(.manual)).tag(Optional<UUID>.none)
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
                } else {
                    TextField(L(.productTypeHint), text: $viewModel.productType)
                    TextField(L(.weightOrQuantity), text: $viewModel.quantityOrWeight)
                }

                DatePicker(L(.deliveryDate), selection: $viewModel.deadline, displayedComponents: [.date, .hourAndMinute])
            }

            Section(L(.finance)) {
                TextField(L(.price), text: $viewModel.priceText)
                    .keyboardType(.decimalPad)
                TextField(L(.cost), text: $viewModel.costText)
                    .keyboardType(.decimalPad)
            }

            Section(L(.statusAndNotes)) {
                Picker(L(.status), selection: $viewModel.status) {
                    ForEach(OrderStatus.allCases) { status in
                        Text(status.title(language: language)).tag(status)
                    }
                }
                TextField(L(.comment), text: $viewModel.notes, axis: .vertical)
                    .lineLimit(3...6)
            }
        }
        .scrollContentBackground(.hidden)
        .background(AppTheme.softBackground)
        .navigationTitle(order == nil ? L(.newOrder) : L(.edit))
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button(L(.cancel)) {
                    dismiss()
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button(L(.save)) {
                    if viewModel.save(order: order, recipes: recipes, modelContext: modelContext) {
                        dismiss()
                    }
                }
                .disabled(!viewModel.isFormValid)
            }
        }
        .onAppear {
            viewModel.load(from: order)
        }
    }

    private var selectedRecipe: Recipe? {
        recipes.first { $0.id == viewModel.recipeID }
    }

    private var recipeUnitSuffix: String {
        selectedRecipe?.baseUnitEnum.shortTitle ?? ""
    }

    private var recipeUnitTitle: String {
        guard let r = selectedRecipe else { return L(.quantity) }
        return r.baseUnitEnum == .grams ? L(.weight) : L(.qty)
    }

    private func localizedError(_ value: String) -> String {
        switch value {
        case "invalid_price":
            return L(.invalidPrice)
        default:
            return value
        }
    }
}
