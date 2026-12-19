import SwiftUI
import TipKit

@main
struct HousholdBudgetApp: App {
    @AppStorage("hasShownOnboarding") var hasShownOnboarding = false
    @AppStorage("hasLoadedOldData") var hasLoadedOldData = false

    @StateObject private var budgetData = BudgetData()
    
    var body: some Scene {
        
        let displayFirstSheetBinding = Binding<Bool>(
            get: {
                if hasShownOnboarding {
                    return false
                }  else {
                    return true
                }
            },
            set: { newValue in 
                if newValue {
                    hasShownOnboarding = false
                }
                else
                {
                    hasShownOnboarding = true
                }
            }
        )
        
        WindowGroup {
            CategoryList(budgetData: budgetData)
                .task {
                    try? Tips.configure([
                        .displayFrequency(.immediate),
                        .datastoreLocation(.applicationDefault)
                    ])
                    
                    // try to load old data type once
                    if !hasLoadedOldData {
                        budgetData.loadOldType()
                        hasLoadedOldData = true
                    }
                    
                    budgetData.loadBudgets()
                }
                .sheet(isPresented: displayFirstSheetBinding) {
                    OnboardingView(model: OnboardingViewModel(type: .start), dismissal: displayFirstSheetBinding)
                        .onDisappear {
                            hasShownOnboarding = true
                        }
                }
                .onChange(of: budgetData.budgets) {
                    budgetData.saveBudgets()
                }
        }
    }
}
