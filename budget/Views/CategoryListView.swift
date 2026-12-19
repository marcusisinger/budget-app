import SwiftUI
import UniformTypeIdentifiers

struct CategoryList: View {
    @State private var columnVisibility =
    NavigationSplitViewVisibility.all
    @ObservedObject var budgetData: BudgetData
    
    @State private var isPresentingConfirm: Bool = false
    
    @State private var isAddingNewBudget = false
    @State private var rename: Bool = false
    @State private var newBudget = ""
    
    @State private var isAddingNewCategory = false
    @State private var newCategory = Category()
    
    @State private var showImporter = false
    @State private var myerror: MyError?
    @State private var isShowingError = false
    
    @State private var selection: Category?
    @State var newSelection: Selection?
    
    func handlePickedTxt(path: URL) {
        do {
            let name = path.deletingPathExtension().lastPathComponent
            try budgetData.loadFromTxt(fileURL: path, name: name)
        }
        catch {
            print("file error")
            myerror = .readfile
            isShowingError = true
        }
    }
    
    var body: some View {
        NavigationSplitView(columnVisibility:$columnVisibility) {
            List(selection: $newSelection) {
                Section(content: {
                    BalanceRow(balance: budgetData.getBalance())
                        .tag(Selection.balance(id: budgetData.getBalance().id))
                }, header: {
                    Text("Balans").font(.callout)
                        .foregroundColor(.secondary)
                        .fontWeight(.bold)
                }, footer: {
                    Text(budgetData.getComment())
                })
                
                ForEach(CategoryType.allCases) { typ in
                    Section(content: {
                        ForEach(budgetData.sortedCategories(categoryType: typ)) { $category in
                            CategoryRow(category: category)
                            //.tag(category)
                                .tag(Selection.category(id: category.id))
                                .swipeActions {
                                    Button(role: .destructive) {
                                        selection = nil
                                        budgetData.remove(category)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                        }
                    }, header: {
                        Text(typ.name)
                            .font(.callout)
                            .foregroundColor(.secondary)
                            .fontWeight(.bold)
                    })
                    //.disabled(categoryData.sortedEvents(typ: typ).isEmpty)
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle(budgetData.currentBudget)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarTitleMenu {
                Text("Välj budget")
                
                ForEach(Array(budgetData.budgets.keys.enumerated()), id: \.element) { index, element in                    
                    Button() {
                        print("Vald budget: \(Array(budgetData.budgets.keys)[index])")
                        budgetData.currentBudget = Array(budgetData.budgets.keys)[index]
                    } label: {
                        if budgetData.currentBudget == element
                        {
                            Label(element, systemImage: "checkmark")
                        }
                        else {
                            Text(element)
                        }
                    }
                }
                Divider()
                Button() {
                    print("lägg till budget")
                    rename = false
                    isAddingNewBudget = true
                } label: {
                    Label("Ny", systemImage: "plus")
                }           
                Button() {
                    print("duplicera")
                    budgetData.duplicateBudget()
                } label: {
                    Label("Duplicera", systemImage: "doc.on.doc.fill")
                } 
                Button() {
                    print("ändra namn")
                    newBudget = budgetData.currentBudget
                    rename = true
                    isAddingNewBudget = true
                } label: {
                    Label("Ändra namn", systemImage: "pencil")
                } 
                Divider()
                ShareLink(
                    "Exportera",
                    item: budgetData.getSharableUrl(),
                    preview: SharePreview("Exportera \(budgetData.currentBudget)")
                )
                Button() {
                    print("Importera")
                    showImporter = true
                } label: {
                    Label("Importera", systemImage: "square.and.arrow.down.fill")
                } 
                Divider()
                Button(role: .destructive) {
                    isPresentingConfirm = true
                } label: {
                    Label("Radera", systemImage: "trash")
                }.disabled(budgetData.budgets.count < 2)
            }
            .confirmationDialog("Vill du verkligen radera budgeten \"\(budgetData.currentBudget)\"?",
                                isPresented: $isPresentingConfirm, titleVisibility: .visible) {
                Button("Radera", role: .destructive) {
                    budgetData.removeBudget(budgetData.currentBudget)
                }
            }
            .toolbar {
                ToolbarItem (placement: .topBarTrailing) {
                    Button {
                        newCategory = Category()
                        isAddingNewCategory = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $isAddingNewCategory) {
                NavigationStack {
                    CategoryEditor(category: $newCategory, balance: budgetData.getBalanceBinding(), editing: false)
                        .navigationTitle("Ny kategori")
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button("Avbryt") {
                                    isAddingNewCategory = false
                                }
                            }
                            ToolbarItem {
                                Button {
                                    budgetData.add(newCategory)
                                    isAddingNewCategory = false
                                } label: {
                                    Text("Lägg till" )
                                }
                                .disabled(newCategory.title.isEmpty)
                            }
                        }
                }
            }
            .sheet(isPresented: $isAddingNewBudget) {
                NavigationStack {
                    BudgetEditor(budgetName: $newBudget)
                        .navigationTitle("Ny budget")
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button() {
                                    rename = false
                                    newBudget = ""
                                    
                                    isAddingNewBudget = false
                                } label: {
                                    Text("Avbryt" )
                                }
                            }
                            ToolbarItem(placement: .confirmationAction) {
                                Button() {
                                    if rename {
                                        budgetData.renameBudget(to:newBudget)
                                    }
                                    else
                                        {
                                        budgetData.addNewBudget(newBudget)
                                    }
                                    budgetData.currentBudget = newBudget
                                    newBudget = ""
                                    rename = false

                                    isAddingNewBudget = false
                                } label: {
                                    Text(rename ? "Ändra" : "Lägg till" )
                                }    
                            }
                        }
                }
            }
            .fileImporter(
                isPresented: $showImporter,
                allowedContentTypes: [UTType.init(filenameExtension: "budget")!],
                allowsMultipleSelection: false
            ) { result in
                switch result {
                case .success(let files):
                    files.forEach { file in
                        // gain access to the directory
                        let gotAccess = file.startAccessingSecurityScopedResource()
                        if !gotAccess { return }
                        // access the directory URL
                        handlePickedTxt(path: file)
                        // release access
                        file.stopAccessingSecurityScopedResource()
                    }
                case .failure(let error):
                    // handle error
                    print(error)
                }
            }
            .alert(isPresented: $isShowingError, error: myerror) { error in
                // If you want buttons other than OK, add here
            } message: { error in
                if let message = error.errorMessage {
                    Text(message)
                }
            }
            // Detta bestämmer vad som händer vid en selection av en cell
        } detail: {
            switch(newSelection) {
            case .balance:
                BalanceView(
                    category: nil, 
                    categories: budgetData.budgets[budgetData.currentBudget], 
                    balance: budgetData.getBalance()
                )
            case .category(let id):
                if let category = budgetData.budgets[budgetData.currentBudget]!.first(where: { $0.id == id }) {
                    if let categoryBinding = budgetData.getBindingToCategory(category) {
                        CategoryEditor(category: categoryBinding, balance: budgetData.getBalanceBinding())
                    }
                }
            default:
                Text("Välj en kategori")
            }
        }.navigationSplitViewStyle(.balanced)
    }
}

struct CategoryList_Previews: PreviewProvider {
    static var previews: some View {
        CategoryList(budgetData: BudgetData())
    }
}
