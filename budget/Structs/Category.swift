import SwiftUI
import CoreTransferable

enum Selection: Hashable {
    case category(id: Category.ID)
    case balance(id: Balance.ID)
}

struct Balance: Identifiable, Hashable, Codable {
    var id = UUID()
    let income: Int
    let expenses: Int
    var absolute: Int {
        return income + expenses
    }
    var fraction: Double {
        return Double(absolute) / Double(income)
    }
}

struct Category: Identifiable, Hashable, Codable {
    var id = UUID()
    var symbol: String = CategorySymbols.randomName()
    var color: RGBAColor = ColorOptions.random().rgbaColor
    var title = ""
    var subcategories = [Subcategory(name: "", value: 0)]
    var categoryType: CategoryType = .expense
    
    var sum: Int {
        switch categoryType {
        case .expense:
            subcategories.reduce(0) { $0 - $1.value}
        case .income:
            subcategories.reduce(0) { $0 + $1.value}       
        }
    }
    
    static func getRandomCategoryName() -> String {
        if let random = names.randomElement() {
            return random
        } else {
            return "Kategori"
        }
    }
    
    static var names = [
        "Hem",
        "Mat",
        "Sparande",
        "Transport",
        "Försäkringar",
        "Shopping",
        "Nöje",
        "Djur"
    ]
    
    static var example = Category(
        symbol: "house.fill",
        title: "Hem",
        subcategories: [
            Subcategory(name: "Lån", value: 3000),
            Subcategory(name: "Amortering", value: 6000),
            Subcategory(name: "Avgift", value: 6000),
            Subcategory(name: "El", value: 1500),
        ]
        )
    
    static var delete = Category(symbol: "trash")
}

