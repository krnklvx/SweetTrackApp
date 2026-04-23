import SwiftUI
import SwiftData

struct OrderDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]

    let order: Order

    @State private var isEditSheetPresented = false
    @State private var showDeleteAlert = false
    @State private var selectedStatus: OrderStatus = .new

    private var language: AppLanguage {
        profiles.first?.language ?? .ru
    }

    private func L(_ key: AppTextKey) -> String {
        AppText.text(key, language: language)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 10) {
                    Text(L(.client))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.8))
                    Text(order.clientName)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(.white)
                    if !order.clientPhone.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Text(order.clientPhone)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white.opacity(0.9))
                    }
                    Text(order.productType)
                        .foregroundStyle(.white.opacity(0.92))
                    Text(order.quantityOrWeight)
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.78))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .appHeroStyle()

                VStack(spacing: 10) {
                    detailRow(L(.deliveryDate), value: order.deadline.formatted(.dateTime.day().month().year().hour().minute()))
                    HStack {
                        Text(L(.status))
                            .foregroundStyle(AppTheme.textSecondary)
                        Spacer()
                        Picker(L(.status), selection: $selectedStatus) {
                            ForEach(OrderStatus.allCases) { status in
                                Text(status.title(language: language)).tag(status)
                            }
                        }
                        .labelsHidden()
                        .pickerStyle(.menu)
                    }
                    if let rec = order.recipe {
                        detailRow(L(.recipe), value: "\(L(.fromMyRecipes)): \(rec.name)")
                    }
                }
                .appCardStyle()

                VStack(spacing: 10) {
                    detailRow(L(.price), value: AppTheme.rubles(order.price))
                    detailRow(L(.cost), value: AppTheme.rubles(order.cost))
                    detailRow(L(.profit), value: AppTheme.rubles(order.profit), valueColor: order.profit >= 0 ? .green : .red)
                }
                .appCardStyle()

                if let recipe = order.recipe, !scaledIngredients(for: recipe).isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(L(.ingredients))
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(AppTheme.textSecondary)
                        if let amount = orderAmountValue {
                            detailRow(
                                L(.weightQty),
                                value: "\(formatNumber(amount)) / \(formatNumber(recipe.baseAmount)) \(recipe.baseUnitEnum.shortTitle(language: language))"
                            )
                        }
                        ForEach(scaledIngredients(for: recipe), id: \.name) { item in
                            detailRow(item.name, value: "\(formatNumber(item.amount)) \(item.unit)")
                        }
                    }
                    .appCardStyle()
                }

                if hasNotes {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(L(.comment))
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(AppTheme.textSecondary)
                        Text(order.notes)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .appCardStyle()
                }

                Button(L(.deleteOrder), role: .destructive) {
                    showDeleteAlert = true
                }
                .frame(maxWidth: .infinity)
                .appCardStyle()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .background(AppTheme.softBackground.ignoresSafeArea())
        .navigationTitle(L(.orderDetails))
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(L(.edit)) {
                    isEditSheetPresented = true
                }
            }
        }
        .sheet(isPresented: $isEditSheetPresented) {
            NavigationStack {
                OrderFormView(order: order)
            }
        }
        .alert(L(.deleteOrderQuestion), isPresented: $showDeleteAlert) {
            Button(L(.delete), role: .destructive, action: deleteOrder)
            Button(L(.cancel), role: .cancel) { }
        } message: {
            Text(L(.cannotUndo))
        }
        .onAppear {
            selectedStatus = order.status
        }
        .onChange(of: selectedStatus) { _, newValue in
            guard order.status != newValue else { return }
            let previousStatus = order.status
            order.status = newValue
            persistStatusChange(previousStatus: previousStatus)
        }
    }

    private var hasNotes: Bool {
        !order.notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var orderAmountValue: Double? {
        let raw = order.quantityOrWeight.replacingOccurrences(of: ",", with: ".")
        let match = raw.range(of: #"\d+(\.\d+)?"#, options: .regularExpression)
        guard let match else { return nil }
        return Double(String(raw[match]))
    }

    private func deleteOrder() {
        modelContext.delete(order)
        dismiss()
    }

    private func persistStatusChange(previousStatus: OrderStatus) {
        do {
            try modelContext.save()
        } catch {
            order.status = previousStatus
            selectedStatus = previousStatus
        }
    }

    private func detailRow(_ title: String, value: String, valueColor: Color = AppTheme.textPrimary) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(AppTheme.textSecondary)
            Spacer()
            Text(value)
                .multilineTextAlignment(.trailing)
                .foregroundStyle(valueColor)
                .fontWeight(.semibold)
        }
    }

    private func scaledIngredients(for recipe: Recipe) -> [(name: String, amount: Double, unit: String)] {
        guard
            let orderAmountValue,
            recipe.baseAmount > 0
        else {
            return []
        }
        let factor = orderAmountValue / recipe.baseAmount
        return recipe.ingredients
            .sorted { $0.sortIndex < $1.sortIndex }
            .map { item in
                (name: item.name, amount: item.amount * factor, unit: item.unit)
            }
    }

    private func formatNumber(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0...2)))
    }
}

#Preview {
    NavigationStack {
        OrderDetailView(
            order: Order(
                clientName: "Дарья",
                clientPhone: "+7 999 123-45-67",
                productType: "Чизкейк",
                quantityOrWeight: "1200 г",
                deadline: .now.addingTimeInterval(86_400),
                price: 5000,
                cost: 2500,
                status: .inProgress,
                notes: "Позвонить за час"
            )
        )
    }
    .modelContainer(
        for: [Order.self, Recipe.self, RecipeIngredient.self, RecipeStep.self, UserProfile.self],
        inMemory: true
    )
}
