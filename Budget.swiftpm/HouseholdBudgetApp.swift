import SwiftUI

@main
struct HousholdBudgetApp: App {
    @StateObject private var categoryData = CategoryData()
    
    var body: some Scene {
        WindowGroup {
            CategoryList(categoryData: categoryData)
                .task {
                    categoryData.load()
                }
                .onChange(of: categoryData.categories) {
                    categoryData.save()
                }
        }
    }
}
