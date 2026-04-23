import SwiftUI
import SwiftData

struct OrderListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Order.deadline, order: .forward) private var orders: [Order]
    @Query private var profiles: [UserProfile]

    @State private var searchText = ""
    @State private var isCreateSheetPresented = false
    @State private var deadlineSort: DeadlineSort = .nearestFirst
    @State private var orderGroupFilter: OrderGroupFilter = .all
    @State private var selectedOrder: Order?

    private var language: AppLanguage {
        profiles.first?.language ?? .ru
    }

    private func L(_ key: AppTextKey) -> String {
        AppText.text(key, language: language)
    }

    private var searchedOrders: [Order] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return orders }
        return orders.filter {
            $0.clientName.localizedCaseInsensitiveContains(q)
            || $0.productType.localizedCaseInsensitiveContains(q)
        }
    }

    private var filteredOrders: [Order] {
        searchedOrders.filter { orderGroupFilter.matches($0.status) }
    }

    var body: some View {
        NavigationStack {
            Group {
                if orders.isEmpty {
                    ContentUnavailableView(
                        L(.noOrdersYet),
                        systemImage: "birthday.cake",
                        description: Text(L(.tapPlusCreateFirstOrder))
                    )
                } else {
                    List {
                        Section {
                            DashboardCardView(orders: filteredOrders)
                                .listRowInsets(EdgeInsets(top: 10, leading: 16, bottom: 2, trailing: 16))
                                .listRowBackground(Color.clear)

                            Picker("Order group", selection: $orderGroupFilter) {
                                ForEach(OrderGroupFilter.allCases) { filter in
                                    Text(filter.title(language: language)).tag(filter)
                                }
                            }
                            .pickerStyle(.segmented)
                            .listRowInsets(EdgeInsets(top: 2, leading: 16, bottom: 6, trailing: 16))
                            .listRowBackground(Color.clear)
                        }

                        Section(L(.orders)) {
                            if filteredOrders.isEmpty {
                                ContentUnavailableView(
                                    L(.nothingFound),
                                    systemImage: "magnifyingglass",
                                    description: Text(L(.tryDifferentSearch))
                                )
                                .listRowInsets(EdgeInsets(top: 18, leading: 16, bottom: 18, trailing: 16))
                                .listRowBackground(Color.clear)
                            } else {
                                let visibleOrders = sortedOrders(filteredOrders)
                                ForEach(visibleOrders) { order in
                                    Button {
                                        selectedOrder = order
                                    } label: {
                                        HStack(spacing: 10) {
                                            VStack(alignment: .leading, spacing: 10) {
                                                HStack {
                                                    Text(order.clientName)
                                                        .font(.headline)
                                                        .foregroundStyle(AppTheme.textPrimary)
                                                    Spacer()
                                                    Text(order.status.title(language: language))
                                                        .font(.caption.weight(.semibold))
                                                        .foregroundStyle(.white)
                                                        .padding(.horizontal, 12)
                                                        .padding(.vertical, 4)
                                                        .background(statusColor(order.status))
                                                        .clipShape(Capsule())
                                                }

                                                Text(order.productType)
                                                    .font(.subheadline)
                                                    .foregroundStyle(AppTheme.textSecondary)

                                                HStack {
                                                    Label {
                                                        Text(order.deadline, format: .dateTime.day().month().year())
                                                    } icon: {
                                                        Image(systemName: "calendar")
                                                    }

                                                    Spacer()

                                                    Text("\(L(.profit)): \(AppTheme.rubles(order.profit))")
                                                        .font(.caption.weight(.semibold))
                                                        .foregroundStyle(order.profit >= 0 ? .green : .red)
                                                }
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                            }

                                            Image(systemName: "chevron.right")
                                                .font(.caption.weight(.bold))
                                                .foregroundStyle(.tertiary)
                                        }
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .appCardStyle()
                                    }
                                    .buttonStyle(.plain)
                                    .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                                    .listRowBackground(Color.clear)
                                }
                                .onDelete { offsets in
                                    deleteOrders(at: offsets, rows: visibleOrders)
                                }
                            }
                        }
                    }
                    .scrollContentBackground(.hidden)
                    .listStyle(.plain)
                    .listSectionSpacing(0)
                }
            }
            .navigationTitle(L(.orders))
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: L(.searchByClientOrProduct))
            .toolbar {
                ToolbarItem(placement: .principal) {
                    AppScreenTitle(text: L(.orders))
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Picker(L(.sort), selection: $deadlineSort) {
                            Text(L(.nearestFirst)).tag(DeadlineSort.nearestFirst)
                            Text(L(.latestFirst)).tag(DeadlineSort.latestFirst)
                        }
                    } label: {
                        Label(L(.sort), systemImage: "arrow.up.arrow.down.circle")
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isCreateSheetPresented = true
                    } label: {
                        Label(L(.newOrder), systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $isCreateSheetPresented) {
                NavigationStack {
                    OrderFormView(order: nil)
                }
            }
            .navigationDestination(item: $selectedOrder) { order in
                OrderDetailView(order: order)
            }
            .background(AppTheme.softBackground.ignoresSafeArea())
        }
    }

    private func statusColor(_ status: OrderStatus) -> Color {
        switch status {
        case .new:
            return AppTheme.accentSecondary
        case .inProgress:
            return .orange
        case .ready:
            return .mint
        case .delivered:
            return .green
        }
    }

    private func deleteOrders(at offsets: IndexSet, rows: [Order]) {
        for index in offsets {
            modelContext.delete(rows[index])
        }
    }

    private func sortedOrders(_ orders: [Order]) -> [Order] {
        switch deadlineSort {
        case .nearestFirst:
            return orders.sorted { $0.deadline < $1.deadline }
        case .latestFirst:
            return orders.sorted { $0.deadline > $1.deadline }
        }
    }
}

private enum DeadlineSort {
    case nearestFirst
    case latestFirst
}

private enum OrderGroupFilter: String, CaseIterable, Identifiable {
    case all
    case active
    case completed

    var id: String { rawValue }

    func title(language: AppLanguage) -> String {
        switch (self, language) {
        case (.all, .ru): return "Все"
        case (.all, .en): return "All"
        case (.active, .ru): return "Активные"
        case (.active, .en): return "Active"
        case (.completed, .ru): return "Завершенные"
        case (.completed, .en): return "Completed"
        }
    }

    func matches(_ status: OrderStatus) -> Bool {
        switch self {
        case .all:
            return true
        case .active:
            return status != .delivered
        case .completed:
            return status == .delivered
        }
    }
}

private struct DashboardCardView: View {
    let orders: [Order]
    @Query private var profiles: [UserProfile]

    private var language: AppLanguage {
        profiles.first?.language ?? .ru
    }

    private func L(_ key: AppTextKey) -> String {
        AppText.text(key, language: language)
    }

    private var totalRevenue: Double {
        orders.reduce(0) { $0 + $1.price }
    }

    private var totalCost: Double {
        orders.reduce(0) { $0 + $1.cost }
    }

    private var totalProfit: Double {
        totalRevenue - totalCost
    }

    var body: some View {
            VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(L(.orders))
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.8))
                    Text("\(orders.count)")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(.white)
                }
                Spacer()
                Image(systemName: "chart.bar.xaxis")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.92))
            }

            HStack(spacing: 12) {
                stat(L(.revenue), AppTheme.rubles(totalRevenue))
                stat(L(.profit), AppTheme.rubles(totalProfit), valueColor: totalProfit >= 0 ? .green : .red)
            }
        }
        .appHeroStyle()
    }

    private func stat(_ title: String, _ value: String, valueColor: Color = .white) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white.opacity(0.9))
            Text(value)
                .font(.title3.weight(.bold))
                .foregroundStyle(valueColor)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 12)
        .padding(.horizontal, 12)
        .background(Color.white.opacity(0.15), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

#Preview {
    OrderListView()
        .modelContainer(
            for: [Order.self, Recipe.self, RecipeIngredient.self, RecipeStep.self, UserProfile.self],
            inMemory: true
        )
}
