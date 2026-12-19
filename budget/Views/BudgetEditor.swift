import SwiftUI

struct BudgetEditor: View {
    
    @FocusState private var focus: Bool
    @Binding var budgetName: String
    
    var body: some View {
        Form {
            Section(header: Text("Namn"),
                    footer: Text("Du kan ändra namnet senare")) {
                TextField("Budget", text: $budgetName)
                    .focused($focus)
                    //.font(.title2)
                    .multilineTextAlignment(.center)
                    //.padding(10)             
            }
        }
        .onAppear() {
            focus = true
        }
    }
    
}
