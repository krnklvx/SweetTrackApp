import SwiftUI
import SwiftData
import PhotosUI

struct ProfilePlaceholderView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var orders: [Order]
    @Query private var profiles: [UserProfile]

    @State private var isEditing = false
    @State private var draftFirstName = ""
    @State private var draftLastName = ""
    @State private var draftCity = ""
    @State private var draftExperienceYears = 0
    @State private var draftLanguage: AppLanguage = .ru
    @State private var draftPhotoData: Data?
    @State private var selectedPhoto: PhotosPickerItem?

    private var profile: UserProfile? {
        profiles.first
    }

    private var provider: ProfileDataProvider {
        ProfileDataProvider(modelContext: modelContext)
    }

    private var language: AppLanguage {
        if isEditing {
            return draftLanguage
        }
        return profile?.language ?? .ru
    }

    private func L(_ key: AppTextKey) -> String {
        AppText.text(key, language: language)
    }

    private var finishedOrdersCount: Int {
        orders.filter { $0.status == .delivered }.count
    }

    private var totalProfit: Double {
        orders.reduce(0) { $0 + $1.profit }
    }

    var body: some View {
        NavigationStack {
            Group {
                if let profile {
                    profileContent(profile) //заполненный профиль
                } else {
                    ProgressView()
                }
            }
            .navigationTitle(L(.profile))
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                ensureProfileExists() //создать профиль если нет
            }
            .sheet(isPresented: $isEditing) { //окно редактирования
                editorSheet
            }
            //загрузка выбранного фото
            .onChange(of: selectedPhoto) { _, newValue in
                guard let item = newValue else { return }
                Task {
                    if let data = try? await item.loadTransferable(type: Data.self) {
                        draftPhotoData = data
                    }
                }
            }
            .background(AppTheme.softBackground)
        }
    }

    @ViewBuilder
    private func profileContent(_ profile: UserProfile) -> some View {
        ScrollView {
            VStack(spacing: 12) {
                HStack(spacing: 14) {
                    profileImage(profile.photoData)
                        .frame(width: 68, height: 68)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(fullName(profile))
                            .font(.title3.weight(.bold))
                            .foregroundStyle(.white)
                        Text("\(profile.language.displayName(in: language)) • \(safeText(profile.city, fallback: L(.cityNotSet)))")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.85))
                    }
                    Spacer()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .appHeroStyle()

                HStack(spacing: 10) {
                    statCard(L(.totalOrders), "\(orders.count)")
                    statCard(L(.completedOrders), "\(finishedOrdersCount)")
                    statCard(L(.totalProfit), AppTheme.rubles(totalProfit), valueColor: totalProfit >= 0 ? .green : .red)
                }

                VStack(spacing: 10) {
                    detailRow(L(.language), value: profile.language.displayName(in: language))
                    detailRow(L(.city), value: safeText(profile.city, fallback: "—"))
                    detailRow(L(.experience), value: AppText.experienceYears(profile.experienceYears, language: language))
                }
                .appCardStyle()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .background(AppTheme.softBackground.ignoresSafeArea())
        .toolbar {
            ToolbarItem(placement: .principal) {
                AppScreenTitle(text: L(.profile))
            }

            ToolbarItem(placement: .topBarTrailing) {
                Button(L(.edit)) {
                    startEditing()
                }
            }
        }
    }

    private var editorSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    VStack(spacing: 10) {
                        sectionTitle(L(.photo))
                        HStack {
                            Spacer()
                            profileImage(draftPhotoData)
                                .frame(width: 100, height: 100)
                            Spacer()
                        }
                        PhotosPicker(
                            selection: $selectedPhoto,
                            matching: .images
                        ) {
                            Label(L(.choosePhoto), systemImage: "photo")
                        }
                    }
                    .appCardStyle()

                    VStack(alignment: .leading, spacing: 12) {
                        sectionTitle(L(.personalInfo))
                        TextField(L(.firstName), text: $draftFirstName)
                        TextField(L(.lastName), text: $draftLastName)
                        TextField(L(.city), text: $draftCity)
                        Stepper(value: $draftExperienceYears, in: 0...60) {
                            Text("\(L(.experience)): \(AppText.experienceYears(draftExperienceYears, language: draftLanguage))")
                        }
                        Picker(L(.language), selection: $draftLanguage) {
                            ForEach(AppLanguage.allCases) { lang in
                                Text(lang.displayName(in: draftLanguage)).tag(lang)
                            }
                        }
                    }
                    .appCardStyle()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .background(AppTheme.softBackground.ignoresSafeArea())
            .navigationTitle(L(.editProfile))
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(L(.cancel)) {
                        isEditing = false
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L(.save)) {
                        saveProfile()
                    }
                    .disabled(draftFirstName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }

    private func ensureProfileExists() {
        _ = provider.ensureProfile()
    }

    private func profileImage(_ data: Data?) -> some View {
        Group {
            if let data, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
            } else {
                Image(systemName: "person.crop.circle.fill")
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(AppTheme.accent)
                    .padding(8)
            }
        }
        .frame(width: 58, height: 58)
        .background(Color.white, in: Circle())
        .clipShape(Circle())
    }

    //склеиваем имя и фамилию
    private func fullName(_ profile: UserProfile) -> String {
        let combined = "\(profile.firstName) \(profile.lastName)".trimmingCharacters(in: .whitespacesAndNewlines)
        return safeText(combined, fallback: L(.noName))
    }

    private func safeText(_ value: String, fallback: String) -> String {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? fallback : trimmed
    }

    private func startEditing() {
        if let profile {
            draftFirstName = profile.firstName
            draftLastName = profile.lastName
            draftCity = profile.city
            draftExperienceYears = profile.experienceYears
            draftLanguage = profile.language
            draftPhotoData = profile.photoData
            selectedPhoto = nil
            isEditing = true
        }
    }

    private func saveProfile() {
        guard let profile else { return }
        provider.updateProfile(
            profile: profile,
            firstName: draftFirstName,
            lastName: draftLastName,
            city: draftCity,
            experienceYears: draftExperienceYears,
            language: draftLanguage,
            photoData: draftPhotoData
        )
        isEditing = false
    }

    private func sectionTitle(_ value: String) -> some View {
        Text(value)
            .font(.caption.weight(.semibold))
            .foregroundStyle(AppTheme.textSecondary)
            .textCase(.uppercase)
    }

    private func statCard(_ title: String, _ value: String, valueColor: Color = AppTheme.textPrimary) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(AppTheme.textSecondary)
            Text(value)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(valueColor)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .appCardStyle()
    }

    private func detailRow(_ title: String, value: String) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(AppTheme.textSecondary)
            Spacer()
            Text(value)
                .fontWeight(.semibold)
                .foregroundStyle(AppTheme.textPrimary)
        }
    }
}

#Preview {
    ProfilePlaceholderView()
        .modelContainer(
            for: [Order.self, Recipe.self, RecipeIngredient.self, RecipeStep.self, UserProfile.self],
            inMemory: true
        )
}
