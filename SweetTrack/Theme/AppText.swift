enum AppTextKey {
    case ordersTab
    case myRecipesTab
    case profileTab
    case ideasTab
    case noOrdersYet
    case tapPlusCreateFirstOrder
    case nothingFound
    case tryDifferentSearch
    case orders
    case profit
    case revenue
    case totalOrders
    case searchByClientOrProduct
    case sort
    case nearestFirst
    case latestFirst
    case newOrder
    case client
    case phone
    case name
    case product
    case weightQty
    case recipe
    case fromMyRecipes
    case deliveryDate
    case status
    case finance
    case price
    case cost
    case comment
    case deleteOrder
    case orderDetails
    case edit
    case deleteOrderQuestion
    case delete
    case cancel
    case cannotUndo
    case clientAndOrder
    case orderSuffix
    case productTypeHint
    case weightOrQuantity
    case statusAndNotes
    case save
    case quantity
    case weight
    case qty
    case invalidPrice
    case noRecipesYet
    case tapPlusAddFirstRecipe
    case tryAnotherQuery
    case base
    case myRecipes
    case searchByProduct
    case productSection
    case title
    case recipeUnit
    case baseGramsAmount
    case basePiecesAmount
    case ingredients
    case addIngredient
    case preparationSteps
    case step
    case addStep
    case newRecipe
    case recipeTitle
    case close
    case profile
    case completedOrders
    case totalProfit
    case language
    case city
    case experience
    case photo
    case choosePhoto
    case personalInfo
    case firstName
    case lastName
    case editProfile
    case noName
    case cityNotSet
    case ideas
    case ideasCouldNotLoad
    case retry
    case loading
    case noIdeasFound
    case unitShort
    case chooseRecipeFirst
}

enum AppText {
    static func experienceYears(_ years: Int, language: AppLanguage) -> String {
        switch language {
        case .en:
            return years == 1 ? "1 year" : "\(years) years"
        case .ru:
            switch years % 10 {
            case 1 where years % 100 != 11:
                return "\(years) год"
            case 2...4 where !(12...14).contains(years % 100):
                return "\(years) года"
            default:
                return "\(years) лет"
            }
        }
    }

    static func text(_ key: AppTextKey, language: AppLanguage) -> String {
        let map = language == .ru ? ru : en
        return map[key] ?? "<?>"
    }

    private static let ru: [AppTextKey: String] = [
        .ordersTab: "Заказы",
        .myRecipesTab: "Мои рецепты",
        .profileTab: "Профиль",
        .ideasTab: "Идеи",
        .noOrdersYet: "Заказов пока нет",
        .tapPlusCreateFirstOrder: "Нажми + и создай первый заказ.",
        .nothingFound: "Ничего не найдено",
        .tryDifferentSearch: "Попробуй другой текст в поиске.",
        .orders: "Заказы",
        .profit: "Прибыль",
        .revenue: "Выручка",
        .totalOrders: "Заказов всего",
        .searchByClientOrProduct: "Поиск по клиенту или изделию",
        .sort: "Сортировка",
        .nearestFirst: "Сначала ближайшие",
        .latestFirst: "Сначала поздние",
        .newOrder: "Новый заказ",
        .client: "Клиент",
        .phone: "Телефон",
        .name: "Имя",
        .product: "Изделие",
        .weightQty: "Вес/кол-во",
        .recipe: "Рецепт",
        .fromMyRecipes: "Из моих рецептов",
        .deliveryDate: "Дата выдачи",
        .status: "Статус",
        .finance: "Финансы",
        .price: "Цена",
        .cost: "Себестоимость",
        .comment: "Комментарий",
        .deleteOrder: "Удалить заказ",
        .orderDetails: "Детали заказа",
        .edit: "Изменить",
        .deleteOrderQuestion: "Удалить заказ?",
        .delete: "Удалить",
        .cancel: "Отмена",
        .cannotUndo: "Это действие нельзя отменить.",
        .clientAndOrder: "Клиент и заказ",
        .orderSuffix: "заказа",
        .productTypeHint: "Тип изделия (торт, капкейки...)",
        .weightOrQuantity: "Вес или количество",
        .statusAndNotes: "Статус и заметки",
        .save: "Сохранить",
        .quantity: "Количество",
        .weight: "Вес",
        .qty: "Кол-во",
        .invalidPrice: "Цена введена неверно",
        .noRecipesYet: "Рецептов пока нет",
        .tapPlusAddFirstRecipe: "Нажми + и добавь первый рецепт.",
        .tryAnotherQuery: "Попробуй другой запрос.",
        .base: "База",
        .myRecipes: "Мои рецепты",
        .searchByProduct: "Поиск по изделию",
        .productSection: "Изделие",
        .title: "Название",
        .recipeUnit: "Единица рецепта",
        .baseGramsAmount: "На сколько грамм (база)",
        .basePiecesAmount: "За сколько штук (база)",
        .ingredients: "Ингредиенты",
        .addIngredient: "Добавить ингредиент",
        .preparationSteps: "Шаги приготовления",
        .step: "Шаг",
        .addStep: "Добавить шаг",
        .newRecipe: "Новый рецепт",
        .recipeTitle: "Рецепт",
        .close: "Закрыть",
        .profile: "Профиль",
        .completedOrders: "Завершено заказов",
        .totalProfit: "Общая прибыль",
        .language: "Язык",
        .city: "Город",
        .experience: "Стаж",
        .photo: "Фото",
        .choosePhoto: "Выбрать фото",
        .personalInfo: "Личные данные",
        .firstName: "Имя",
        .lastName: "Фамилия",
        .editProfile: "Редактировать профиль",
        .noName: "Без имени",
        .cityNotSet: "Город не указан",
        .ideas: "Идеи",
        .ideasCouldNotLoad: "Не получилось загрузить список.",
        .retry: "Повторить",
        .loading: "Загрузка...",
        .noIdeasFound: "Список идей пока пуст",
        .unitShort: "Ед.",
        .chooseRecipeFirst: "Сначала выбери рецепт из моих рецептов"
    ]

    private static let en: [AppTextKey: String] = [
        .ordersTab: "Orders",
        .myRecipesTab: "My recipes",
        .profileTab: "Profile",
        .ideasTab: "Ideas",
        .noOrdersYet: "No orders yet",
        .tapPlusCreateFirstOrder: "Tap + to create your first order.",
        .nothingFound: "Nothing found",
        .tryDifferentSearch: "Try a different search text.",
        .orders: "Orders",
        .profit: "Profit",
        .revenue: "Revenue",
        .totalOrders: "Total orders",
        .searchByClientOrProduct: "Search by client or product",
        .sort: "Sort",
        .nearestFirst: "Nearest first",
        .latestFirst: "Latest first",
        .newOrder: "New order",
        .client: "Client",
        .phone: "Phone",
        .name: "Name",
        .product: "Product",
        .weightQty: "Weight/qty",
        .recipe: "Recipe",
        .fromMyRecipes: "From my recipes",
        .deliveryDate: "Delivery date",
        .status: "Status",
        .finance: "Finance",
        .price: "Price",
        .cost: "Cost",
        .comment: "Comment",
        .deleteOrder: "Delete order",
        .orderDetails: "Order details",
        .edit: "Edit",
        .deleteOrderQuestion: "Delete order?",
        .delete: "Delete",
        .cancel: "Cancel",
        .cannotUndo: "This action can't be undone.",
        .clientAndOrder: "Client and order",
        .orderSuffix: "order",
        .productTypeHint: "Product type (cake, cupcakes...)",
        .weightOrQuantity: "Weight or quantity",
        .statusAndNotes: "Status and notes",
        .save: "Save",
        .quantity: "Quantity",
        .weight: "Weight",
        .qty: "Qty",
        .invalidPrice: "Invalid price format",
        .noRecipesYet: "No recipes yet",
        .tapPlusAddFirstRecipe: "Tap + and add your first recipe.",
        .tryAnotherQuery: "Try another query.",
        .base: "Base",
        .myRecipes: "My recipes",
        .searchByProduct: "Search by product",
        .productSection: "Product",
        .title: "Name",
        .recipeUnit: "Recipe unit",
        .baseGramsAmount: "Base grams amount",
        .basePiecesAmount: "Base pieces amount",
        .ingredients: "Ingredients",
        .addIngredient: "Add ingredient",
        .preparationSteps: "Preparation steps",
        .step: "Step",
        .addStep: "Add step",
        .newRecipe: "New recipe",
        .recipeTitle: "Recipe",
        .close: "Close",
        .profile: "Profile",
        .completedOrders: "Completed orders",
        .totalProfit: "Total profit",
        .language: "Language",
        .city: "City",
        .experience: "Experience",
        .photo: "Photo",
        .choosePhoto: "Choose photo",
        .personalInfo: "Personal info",
        .firstName: "First name",
        .lastName: "Last name",
        .editProfile: "Edit profile",
        .noName: "No name",
        .cityNotSet: "City is not set",
        .ideas: "Ideas",
        .ideasCouldNotLoad: "Could not load the list.",
        .retry: "Retry",
        .loading: "Loading...",
        .noIdeasFound: "Ideas list is empty",
        .unitShort: "Unit",
        .chooseRecipeFirst: "Choose a recipe from My recipes first"
    ]
}
