import Foundation
import SwiftData

@MainActor
final class OrderFormViewModel: ObservableObject {
    @Published var clientName = ""
    @Published var clientPhone = ""
    @Published var productType = ""
    @Published var quantityOrWeight = ""
    @Published var deadline = Date()
    @Published var priceText = ""
    @Published var costText = ""
    @Published var status: OrderStatus = .new
    @Published var notes = ""

    @Published var recipeID: UUID?
    @Published var recipeAmountText = ""

    @Published var saveError: String?
    private var isNewOrderMode = true

    func load(from order: Order?) {
        saveError = nil
        isNewOrderMode = order == nil
        recipeID = order?.recipe?.id
        recipeAmountText = ""

        if let order {
            clientName = order.clientName
            clientPhone = order.clientPhone
            productType = order.productType
            quantityOrWeight = order.quantityOrWeight
            deadline = order.deadline
            priceText = String(order.price)
            costText = String(order.cost)
            status = order.status
            notes = order.notes
            if order.recipe != nil {
                recipeAmountText = Self.numberPrefix(from: order.quantityOrWeight)
            }
        } else {
            clientName = ""
            clientPhone = ""
            productType = ""
            quantityOrWeight = ""
            deadline = Date()
            priceText = ""
            costText = ""
            status = .new
            notes = ""
            recipeID = nil
        }
    }

    private static func numberPrefix(from s: String) -> String {
        let trimmed = s.trimmingCharacters(in: .whitespaces)
        let head = String(trimmed.prefix { $0.isNumber || $0 == "." || $0 == "," })
        return head.replacingOccurrences(of: ",", with: ".")
    }

    var isFormValid: Bool {
        guard !trimmed(clientName).isEmpty, parsedDouble(from: priceText) != nil else {
            return false
        }
        if isNewOrderMode && recipeID == nil {
            return false
        }
        if recipeID != nil {
            guard let amount = parsedDouble(from: recipeAmountText), amount > 0 else {
                return false
            }
        }
        return recipeID != nil || !trimmed(productType).isEmpty
    }

    func save(order: Order?, recipes: [Recipe], modelContext: ModelContext, language: AppLanguage) -> Bool {
        saveError = nil

        guard let price = parsedDouble(from: priceText) else {
            saveError = "invalid_price"
            return false
        }
        let cost = parsedDouble(from: costText) ?? 0
        let chosenRecipe = recipes.first { $0.id == recipeID }
        if order == nil && chosenRecipe == nil {
            saveError = "recipe_required"
            return false
        }

        if let order {
            order.clientName = clientName
            order.clientPhone = trimmed(clientPhone)
            order.deadline = deadline
            order.price = price
            order.cost = cost
            order.status = status
            order.notes = notes
            if let rec = chosenRecipe {
                let amount = parsedDouble(from: recipeAmountText) ?? 0
                order.recipe = rec
                order.productType = rec.name
                order.quantityOrWeight = formatQty(amount, unit: rec.baseUnitEnum.shortTitle(language: language))
            } else {
                order.recipe = nil
                order.productType = productType
                order.quantityOrWeight = quantityOrWeight
            }
        } else if let rec = chosenRecipe {
            let amount = parsedDouble(from: recipeAmountText) ?? 0
            let newOrder = Order(
                clientName: clientName,
                clientPhone: trimmed(clientPhone),
                productType: rec.name,
                quantityOrWeight: formatQty(amount, unit: rec.baseUnitEnum.shortTitle(language: language)),
                deadline: deadline,
                price: price,
                cost: cost,
                status: status,
                notes: notes,
                recipe: rec
            )
            modelContext.insert(newOrder)
        }

        return true
    }

    private func formatQty(_ value: Double, unit: String) -> String {
        if value == floor(value) {
            return "\(Int(value)) \(unit)"
        }
        return "\(value) \(unit)"
    }

    private func parsedDouble(from string: String) -> Double? {
        Double(string.replacingOccurrences(of: ",", with: "."))
    }

    private func trimmed(_ string: String) -> String {
        string.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
