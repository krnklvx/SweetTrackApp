import SwiftUI

enum AppTheme {
    static let accent = Color(red: 0.78, green: 0.15, blue: 0.45)
    static let accentSecondary = Color(red: 0.92, green: 0.42, blue: 0.64)
    static let softBackground = Color(red: 0.99, green: 0.95, blue: 0.97)
    static let surface = Color.white.opacity(0.95)
    static let border = Color.white.opacity(0.42)
    static let textPrimary = Color(red: 0.18, green: 0.08, blue: 0.14)
    static let textSecondary = Color(red: 0.44, green: 0.29, blue: 0.37)

    static let appGradient = LinearGradient(
        colors: [
            Color(red: 0.45, green: 0.06, blue: 0.24),
            Color(red: 0.66, green: 0.10, blue: 0.37),
            Color(red: 0.82, green: 0.24, blue: 0.53)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let heroGradient = LinearGradient(
        colors: [
            Color(red: 0.55, green: 0.09, blue: 0.30),
            Color(red: 0.76, green: 0.17, blue: 0.44),
            Color(red: 0.90, green: 0.42, blue: 0.63)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static func rubles(_ value: Double) -> String {
        "\(value.formatted(.number.precision(.fractionLength(0...2)))) ₽"
    }
}

struct AppCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(14)
            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(AppTheme.border, lineWidth: 1)
            )
            .shadow(color: AppTheme.accent.opacity(0.14), radius: 16, x: 0, y: 8)
    }
}

struct AppHeroModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(18)
            .background(AppTheme.heroGradient, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
            .shadow(color: AppTheme.accent.opacity(0.30), radius: 20, x: 0, y: 12)
    }
}

extension View {
    func appCardStyle() -> some View {
        modifier(AppCardModifier())
    }

    func appHeroStyle() -> some View {
        modifier(AppHeroModifier())
    }
}

struct AppScreenTitle: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(.title2, design: .rounded).weight(.bold))
            .foregroundStyle(AppTheme.textPrimary)
    }
}

struct AppSectionTitle: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .foregroundStyle(AppTheme.textSecondary)
            .textCase(.uppercase)
    }
}

struct AppDetailRow: View {
    let title: String
    let value: String
    var valueColor: Color = AppTheme.textPrimary

    var body: some View {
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
}
