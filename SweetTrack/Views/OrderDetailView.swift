import SwiftUI
import SwiftData

struct OrderDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]

    let order: Order

    @State private var isEditSheetPresented = false
    @State private var showDeleteAlert = false

    private var language: AppLanguage {
        profiles.first?.language ?? .ru
    }

    private func L(_ key: AppTextKey) -> String {
        AppText.text(key, language: language)
    }

    var body: some View {
        List {
            Section(L(.client)) {
                LabeledContent(L(.name), value: order.clientName)
                LabeledContent(L(.product), value: order.productType)
                LabeledContent(L(.weightQty), value: order.quantityOrWeight)
            }

            if let rec = order.recipe {
                Section(L(.recipe)) {
                    LabeledContent(L(.fromMyRecipes), value: rec.name)
                }
            }

            Section(L(.deadlineAndStatus)) {
                LabeledContent(L(.deliveryDate)) {
                    Text(order.deadline, format: .dateTime.day().month().year().hour().minute())
                }
                LabeledContent(L(.status), value: order.status.title(language: language))
            }

            Section(L(.finance)) {
                LabeledContent(L(.price), value: AppTheme.rubles(order.price))
                LabeledContent(L(.cost), value: AppTheme.rubles(order.cost))
                LabeledContent(L(.profit), value: AppTheme.rubles(order.profit))
                    .foregroundStyle(order.profit >= 0 ? .green : .red)
            }

            if hasNotes {
                Section(L(.comment)) {
                    Text(order.notes)
                }
            }

            Section {
                Button(L(.deleteOrder), role: .destructive) {
                    showDeleteAlert = true
                }
            }
        }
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
    }

    private var hasNotes: Bool {
        !order.notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func deleteOrder() {
        modelContext.delete(order)
        dismiss()
    }
}
