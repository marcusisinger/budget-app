import SwiftUI
import TipKit

struct CategoryEditor: View {
    @Binding var category: Category
    @Binding var balance: Balance
    var editing: Bool = true
    
    private var idiom : UIUserInterfaceIdiom { UIDevice.current.userInterfaceIdiom }
    @Environment(\.dismiss) private var dismiss
    @FocusState var focusedSubcategory: Subcategory?
    @State private var isPickingSymbol = false
    private let icontip = IconTip()
    
    var body: some View {
        List {
            HStack {
                Button {
                    isPickingSymbol.toggle()
                } label: {
                    Image(systemName: category.symbol)
                        .imageScale(.large)
                        .foregroundColor(Color(category.color))
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 5)
                .padding(.vertical, 10)
                .popoverTip(icontip)

                TextField("Kategori", text: $category.title)
                    .font(.title2)
                Spacer()
                Text("\(category.sum) kr").fontWeight(/*@START_MENU_TOKEN@*/.bold/*@END_MENU_TOKEN@*/)
            }
            .padding(.top, 5)
            .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }
            
            HStack {
                Spacer()
                Picker("Typ", selection: $category.categoryType) {
                    ForEach(CategoryType.allCases) { value in
                        Text(value.name)
                            .tag(value)
                    }
                }
                .pickerStyle(.segmented)
                .fixedSize()
            Spacer()
            }.padding(.vertical, 5)
            .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }

            
            ForEach($category.subcategories) { $item in
                SubcategoryRow(subcategory: $item, focusedSub: $focusedSubcategory)
            }
            
            .onDelete(perform: { indexSet in
                category.subcategories.remove(atOffsets: indexSet)
            })
            
            Button {
                let newSubcat = Subcategory(name: "", value: 0)
                category.subcategories.append(newSubcat)
                focusedSubcategory = newSubcat
            } label: {
                HStack {
                    Image(systemName: "plus")
                    Text(category.categoryType == .expense ? "Ny utgift" : "Ny inkomst")
                }
            }
            .buttonStyle(.borderless)
            
            if editing {
                Section(content: {
                    BalanceView(category: category, categories: nil, balance: nil)
                }, header: {
                    Text("Andel")
                }
                )
                
                if (idiom == .phone) {
                    Section (content: {
                        BalanceRow(balance: balance)
                    }, header: {
                        Text("Balans")
                    })
                }
            }
        }.listRowSeparator(.hidden, edges: .all)
        
#if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
#endif
        .sheet(isPresented: $isPickingSymbol) {
            SymbolPicker(category: $category)
        }
    }
}

struct CategoryEditor_Previews: PreviewProvider {
    static var previews: some View {
        CategoryEditor(
            category: .constant(Category()), 
            balance: .constant(
                Balance(income: 1000, expenses: 1000)
            ))
            .environmentObject(BudgetData())
    }
}
