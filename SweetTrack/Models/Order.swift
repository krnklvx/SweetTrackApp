import Foundation
import SwiftData

enum OrderStatus: String, Codable, CaseIterable, Identifiable {
    case new = "Новый"
    case inProgress = "В работе"
    case ready = "Готов"
    case delivered = "Выдан"

    var id: String { rawValue }

    func title(language: AppLanguage) -> String {
        switch (self, language) {
        case (.new, .ru): return "Новый"
        case (.new, .en): return "New"
        case (.inProgress, .ru): return "В работе"
        case (.inProgress, .en): return "In progress"
        case (.ready, .ru): return "Готов"
        case (.ready, .en): return "Ready"
        case (.delivered, .ru): return "Выдан"
        case (.delivered, .en): return "Delivered"
        }
    }
}

@Model
final class Order {
    @Attribute(.unique) var id: UUID
    var clientName: String
    var clientPhone: String
    var productType: String
    var quantityOrWeight: String
    var deadline: Date
    var price: Double
    var cost: Double
    var status: OrderStatus
    var notes: String
    var createdAt: Date

    var recipe: Recipe?

    init(
        id: UUID = UUID(),
        clientName: String,
        clientPhone: String = "",
        productType: String,
        quantityOrWeight: String,
        deadline: Date,
        price: Double,
        cost: Double,
        status: OrderStatus = .new,
        notes: String = "",
        createdAt: Date = .now,
        recipe: Recipe? = nil
    ) {
        self.id = id
        self.clientName = clientName
        self.clientPhone = clientPhone
        self.productType = productType
        self.quantityOrWeight = quantityOrWeight
        self.deadline = deadline
        self.price = price
        self.cost = cost
        self.status = status
        self.notes = notes
        self.createdAt = createdAt
        self.recipe = recipe
    }

    var profit: Double {
        price - cost
    }
}
