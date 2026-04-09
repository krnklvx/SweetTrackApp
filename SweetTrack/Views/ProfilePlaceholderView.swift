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

    private var language: AppLanguage {
        profile?.language ?? .ru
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
                    if profile.isLoggedIn {
                        profileContent(profile) //заполненный профиль
                    } else {
                        ContentUnavailableView(
                            L(.profileIsEmpty),
                            systemImage: "person.crop.circle.badge.plus",
                            description: Text(L(.tapSignInToFillProfile))
                        )
                        .toolbar {
                            ToolbarItem(placement: .topBarTrailing) {
                                Button(L(.signIn)) {
                                    startEditing()
                                }
                            }
                        }
                    }
                } else {
                    ProgressView()
                }
            }
            .navigationTitle(L(.profile))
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
        List {
            Section {
                HStack(spacing: 12) {
                    profileImage(profile.photoData)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(fullName(profile))
                            .font(.title3.weight(.semibold))
                        Text("\(profile.language.title) • \(safeText(profile.city, fallback: L(.cityNotSet)))")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 4)
            }

            Section(L(.stats)) {
                LabeledContent(L(.totalOrders), value: "\(orders.count)")
                LabeledContent(L(.completedOrders), value: "\(finishedOrdersCount)")
                LabeledContent(L(.totalProfit), value: AppTheme.rubles(totalProfit))
                    .foregroundStyle(totalProfit >= 0 ? .green : .red)
            }

            Section(L(.settings)) {
                LabeledContent(L(.language), value: profile.language.title)
                LabeledContent(L(.city), value: safeText(profile.city, fallback: "—"))
                LabeledContent(L(.experience), value: experienceText(profile.experienceYears))
            }

            Section {
                Button(L(.signOut), role: .destructive) {
                    logout(profile)
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(L(.edit)) {
                    startEditing()
                }
            }
        }
    }

    private var editorSheet: some View {
        NavigationStack {
            Form {
                Section(L(.photo)) {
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

                Section(L(.personalInfo)) {
                    TextField(L(.firstName), text: $draftFirstName)
                    TextField(L(.lastName), text: $draftLastName)
                    TextField(L(.city), text: $draftCity)
                    Stepper(value: $draftExperienceYears, in: 0...60) {
                        Text("\(L(.experience)): \(experienceText(draftExperienceYears, language: draftLanguage))")
                    }
                    Picker(L(.language), selection: $draftLanguage) {
                        ForEach(AppLanguage.allCases) { language in
                            Text(language.title).tag(language)
                        }
                    }
                }
            }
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
        if profiles.isEmpty {
            modelContext.insert(UserProfile())
        }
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

    private func experienceText(_ years: Int, language: AppLanguage? = nil) -> String {
        let selectedLanguage = language ?? self.language
        if selectedLanguage == .en {
            return years == 1 ? "1 year" : "\(years) years"
        }
        switch years % 10 {
        case 1 where years % 100 != 11:
            return "\(years) год"
        case 2...4 where !(12...14).contains(years % 100):
            return "\(years) года"
        default:
            return "\(years) лет"
        }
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
        profile.firstName = draftFirstName.trimmingCharacters(in: .whitespacesAndNewlines)
        profile.lastName = draftLastName.trimmingCharacters(in: .whitespacesAndNewlines)
        profile.city = draftCity.trimmingCharacters(in: .whitespacesAndNewlines)
        profile.experienceYears = draftExperienceYears
        profile.language = draftLanguage
        profile.photoData = draftPhotoData
        profile.isLoggedIn = true
        isEditing = false
    }

    private func logout(_ profile: UserProfile) {
        profile.firstName = ""
        profile.lastName = ""
        profile.city = ""
        profile.experienceYears = 0
        profile.photoData = nil
        profile.language = .ru
        profile.isLoggedIn = false
        draftFirstName = ""
        draftLastName = ""
        draftCity = ""
        draftExperienceYears = 0
        draftPhotoData = nil
        draftLanguage = .ru
        selectedPhoto = nil
    }
}

