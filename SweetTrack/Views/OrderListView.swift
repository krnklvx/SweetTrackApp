import SwiftUI
import SwiftData

struct OrderListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Order.deadline, order: .forward) private var orders: [Order]
    @Query private var profiles: [UserProfile]

    @State private var searchText = ""
    @State private var isCreateSheetPresented = false
    @State private var deadlineSort: DeadlineSort = .nearestFirst

    private var language: AppLanguage {
        profiles.first?.language ?? .ru
    }

    private func L(_ key: AppTextKey) -> String {
        AppText.text(key, language: language)
    }

    private var filteredOrders: [Order] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return orders }
        return orders.filter {
            $0.clientName.lowercased().contains(q) || $0.productType.lowercased().contains(q)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if filteredOrders.isEmpty {
                    if orders.isEmpty {
                        ContentUnavailableView(
                            L(.noOrdersYet),
                            systemImage: "birthday.cake",
                            description: Text(L(.tapPlusCreateFirstOrder))
                        )
                    } else {
                        ContentUnavailableView(
                            L(.nothingFound),
                            systemImage: "magnifyingglass",
                            description: Text(L(.tryDifferentSearch))
                        )
                    }
                } else {
                    let visibleOrders = sortedOrders(filteredOrders)
                    List {
                        Section {
                            DashboardCardView(orders: filteredOrders)
                                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                                .listRowBackground(Color.clear)
                        }

                        Section(L(.orders)) {
                            ForEach(visibleOrders) { order in
                                NavigationLink {
                                    OrderDetailView(order: order)
                                } label: {
                                    VStack(alignment: .leading, spacing: 8) {
                                        HStack {
                                            Text(order.clientName)
                                                .font(.headline)
                                            Spacer()
                                            Text(order.status.title(language: language))
                                                .font(.caption)
                                                .foregroundStyle(.white)
                                                .padding(.horizontal, 10)
                                                .padding(.vertical, 4)
                                                .background(AppTheme.accent)
                                                .clipShape(Capsule())
                                        }

                                        Text(order.productType)
                                            .font(.subheadline)
                                            .foregroundStyle(.secondary)

                                        HStack {
                                            Label {
                                                Text(order.deadline, format: .dateTime.day().month().year())
                                            } icon: {
                                                Image(systemName: "calendar")
                                            }

                                            Spacer()

                                            Text("\(L(.profit)): \(AppTheme.rubles(order.profit))")
                                                .font(.caption)
                                                .foregroundStyle(order.profit >= 0 ? .green : .red)
                                        }
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    }
                                    .padding(.vertical, 6)
                                }
                                .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                                .listRowBackground(Color.clear)
                            }
                            .onDelete { offsets in
                                deleteOrders(at: offsets, from: visibleOrders)
                            }
                        }
                    }
                    .scrollContentBackground(.hidden)
                    .background(AppTheme.softBackground)
                }
            }
            .navigationTitle("SweetTrack")
            .searchable(text: $searchText, prompt: L(.searchByClientOrProduct))
            .toolbar {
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
            .background(AppTheme.softBackground)
        }
    }

    private func deleteOrders(at offsets: IndexSet, from filteredOrders: [Order]) {
        for index in offsets {
            modelContext.delete(filteredOrders[index])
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
            HStack {
                stat(L(.orders), "\(orders.count)")
                Spacer()
                stat(L(.revenue), AppTheme.rubles(totalRevenue))
                Spacer()
                stat(L(.profit), AppTheme.rubles(totalProfit))
            }
        }
        .padding()
        .background(
            LinearGradient(
                colors: [AppTheme.accent.opacity(0.22), AppTheme.accent.opacity(0.08)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 16)
        )
    }

    private func stat(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.subheadline.weight(.semibold))
        }
    }
}
