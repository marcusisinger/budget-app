import SwiftUI

extension Dictionary {
    mutating func switchKey(fromKey: Key, toKey: Key) {
        if let entry = removeValue(forKey: fromKey) {
            self[toKey] = entry
        }
    }
} 

class BudgetData: ObservableObject {

    @Published var currentBudget: String = "" 
        
    @Published var budgets: [String: [Category]] =  ["Exempelbudget": [
        Category(symbol: "house.fill", 
                 color: Color.blue.rgbaColor, 
                 title: "Hem", 
                 subcategories: [
                    Subcategory(name: "Ränta", value: 3000),
                    Subcategory(name: "Amortering", value: 6000),
                    Subcategory(name: "Avgift Brf", value: 6000),
                    Subcategory(name: "El", value: 1500)
                 ]
                ),
        Category(symbol: "basket.fill", 
                 color: Color.yellow.rgbaColor, 
                 title: "Mat", 
                 subcategories: [
                    Subcategory(name: "Livsmedel", value: 8000),
                    Subcategory(name: "Restaurang", value: 1000)
                 ]
                ),
        Category(symbol: "car.fill", 
                 color: Color.red.rgbaColor, 
                 title: "Transport", 
                 subcategories: [
                    Subcategory(name: "Billån", value: 2500),
                    Subcategory(name: "Bensin", value: 800)
                 ]
                ),
        Category(symbol: "banknote.fill",
                 color: Color.green.rgbaColor,
                 title: "Lön",
                 subcategories: [
                    Subcategory(name: "Kalle", value: 20000),
                    Subcategory(name: "Molly", value: 23000),
                 ],
                 categoryType: .income
                )
    ]
    ] // dict init
    
    /*
    init() {
        currentBudget = budgets.keys.first!
    }
    */
    
    func getNewUniqueKey(_ key: String) -> String {
        var i = 0
        var lastChar = 0
        
        repeat {
            i += 1
            if let k = key.last!.wholeNumberValue
                {
                lastChar = k
            }
        } while (lastChar == i)
        
        let newKey = "\(key)\(i)"
        if budgets.keys.contains(newKey)
            {
            return getNewUniqueKey(newKey)
        }
        
        return newKey
    }
    
    func duplicateBudget() {
        let key = self.currentBudget
        if budgets.keys.contains(key)
        {
            let newKey = getNewUniqueKey(key)
            budgets[newKey] = budgets[key]
            self.currentBudget = newKey
        }
    }
    
    func addNewBudget(_ key: String) {
        if !budgets.keys.contains(key)
        {
            budgets[key] = []
        }
    }
    
    func addBudget(key: String, budget: [Category]) {
        if !budgets.keys.contains(key)
        {
            budgets[key] = budget
        }
    }
    
    func getCurrentBudget() -> String {
        if self.budgets[self.currentBudget] != nil {
            return self.currentBudget
        }
        else {
            currentBudget = budgets.keys.first!
            return self.currentBudget
        }
    }
    
    func removeBudget(_ key: String) {
        if budgets.count > 1
        {
            budgets.removeValue(forKey: key)
            currentBudget = budgets.keys.first!
        }
    }
    
    func add(_ category: Category) {
        budgets[currentBudget]!.append(category)
    }
    
    func remove(_ category: Category) {
        budgets[currentBudget]!.removeAll { $0.id == category.id}
    }
    
    func renameBudget(to: String) {
        budgets.switchKey(fromKey: currentBudget, toKey: to)
    }
    
    func getBalance() -> Balance {
        return Balance(income: getSumOfCategories(categoryType: .income), expenses: getSumOfCategories(categoryType: .expense))
    }
    
    func getBalanceBinding() -> Binding<Balance> {
        /* Code to get the index.... */
        var balance = Balance(income: getSumOfCategories(categoryType: .income), expenses: getSumOfCategories(categoryType: .expense))
        
        return Binding(get: {balance}, set: {balance = $0})
        //    return Binding(get: {index}, set: {_ in }) // alternate 
    }
    
    func getComment() -> String {
        let balance = getBalance()
        
        if balance.income == 0 && balance.expenses == 0 {
            return "Börja med att lägga till en inkomst för att veta hur mycket du har att röra dig med."
        }
        if balance.income > 0 && balance.expenses == 0 {
            return "Lägg nu till dina fasta utgifter, dvs kostnader som återkommer varje månad."
        }
        else if balance.absolute < 0
        {
            return "Budgetunderskott."
        }
        else if balance.absolute == 0
            {
            return "Din budget går ihop i teorin, men försök ta höjd för oväntade utgifter."
        }
        else if balance.fraction < 0.1 && balance.absolute < 2000
        {
            return "Din budget börjar se stram ut, se om du kan skära ner på någon utgift."
        }
        else if balance.fraction < 0.2
        {
            return "Efter alla utgifter återstår \(String(format:"%.1f", balance.fraction*100))% av inkomsterna."
        }
        else {
            return Bool.random() ? "Ser bra ut, här finns plats för fler utgifter." : "Ser bra ut, det här ska du klara."
        }
    }
    
    func getSumOfCategories(categoryType: CategoryType) -> Int {
        return self.budgets[getCurrentBudget()]?
            .filter { $0.categoryType == categoryType}
            .reduce(0) { $0 + $1.sum} ?? 0
    }
    
    func sortedCategories(categoryType: CategoryType) -> Binding<[Category]> {
        Binding<[Category]>(
            get: {
                self.budgets[self.getCurrentBudget()]!
                    .filter { $0.categoryType == categoryType}
                    .sorted {categoryType == .expense ? $0.sum < $1.sum : $0.sum > $1.sum }
            },
            set: { cats in
                for cat in cats {
                    if let index =  self.budgets[self.getCurrentBudget()]!.firstIndex(where: { $0.id == cat.id }) {
                        self.budgets[self.getCurrentBudget()]![index] = cat
                    }
                }
            }
        )
    }
    
    func getBindingToCategory(_ category: Category) -> Binding<Category>? {
        Binding<Category>(
            get: {
                guard let index =  self.budgets[self.getCurrentBudget()]!.firstIndex(where: { $0.id == category.id }) else { return Category.delete }
                return self.budgets[self.getCurrentBudget()]![index]
            },
            set: { category in
                guard let index = self.budgets[self.getCurrentBudget()]!.firstIndex(where: { $0.id == category.id }) else { return }
                self.budgets[self.getCurrentBudget()]![index] = category
               }
        )
    }

    // Keep for backwards comp, load previous data
    private static func getCategoriesFileURL() throws -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("categories.data")
    }
    
    // function to load previous data, before data structure changed
    func loadOldType() {
        do {
            let fileURL = try BudgetData.getCategoriesFileURL()
            let data = try Data(contentsOf: fileURL)
            let categories = try JSONDecoder().decode([Category].self, from: data)
            print("Categories loaded: \(categories.count)")
            self.addBudget(key: "DinBudget", budget: categories)
        } catch {
            print("Failed to load from file, previous data could not be rescued.")
        }
    }
    
    private static func getBudgetsFileURL() throws -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("budgets.data")
    }
    
    func loadBudgets() {
        do {
            let fileURL = try BudgetData.getBudgetsFileURL()
            let data = try Data(contentsOf: fileURL)
            budgets = try JSONDecoder().decode([String: [Category]].self, from: data) // change
            print("Budgets loaded: \(budgets.count)")
        } catch {
            print("Failed to load from file. Example data used")
            self.saveBudgets()
        }
    }
    
    func saveBudgets() {
        do {
            let fileURL = try BudgetData.getBudgetsFileURL()
            let data = try JSONEncoder().encode(budgets) // TODO change
            try data.write(to: fileURL, options: [.atomic, .completeFileProtection])
            print("Budgets saved")
        } catch {
            print("Unable to save budget")
        }
    }
    
    func loadFromTxt(fileURL: URL, name: String) throws {
        let data = try Data(contentsOf: fileURL)
        let categories = try JSONDecoder().decode([Category].self, from: data)
        print("Categories loaded from file: \(categories.count)")
        let new = getNewUniqueKey(name)
        self.addBudget(key: new, budget: categories)
        self.currentBudget = new
    }
    
    func getSharableUrl() -> URL {
        do {
            let tempFolder = FileManager.default.temporaryDirectory
            let fileName = "\(getCurrentBudget()).budget"
            let tempURL = tempFolder.appendingPathComponent(fileName)
            let data = try JSONEncoder().encode(budgets[getCurrentBudget()]) // TODO change
            try data.write(to: tempURL)
            return tempURL
        } catch {
            print("Unable to save budget")
            return URL(string: "")!
        }
    }
}

enum CategoryType: String, CaseIterable, Identifiable, Codable {
    case income = "Inkomster"
    case expense = "Utgifter"
    
    var id: String { self.rawValue }
    var name: String { self.rawValue }
}

