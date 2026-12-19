import SwiftUI

struct CategoryEditor: View {
    @Binding var category: Category
    
    @Environment(\.dismiss) private var dismiss
    @FocusState var focusedSubcategory: Subcategory?
    @State private var isPickingSymbol = false
    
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
                
                TextField("Ny kategori", text: $category.title)
                    .font(.title2)
                Spacer()
                Text("\(category.sum) kr").fontWeight(/*@START_MENU_TOKEN@*/.bold/*@END_MENU_TOKEN@*/)
            }
            .padding(.top, 5)
            .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }
            
            HStack {
                Picker("Expense", selection: $category.categoryType) {
                    ForEach(CategoryType.allCases) { value in
                        Text(value.name)
                            .tag(value)
                    }
                }
                .pickerStyle(.segmented)
            
            }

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
            
            if (category.sum != 0) {
                Section(content: {
                    BalanceView(category: category, categories: nil)
                })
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
        CategoryEditor(category: .constant(Category()))
            .environmentObject(CategoryData())
    }
}
