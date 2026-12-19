import SwiftUI
import Combine

struct SubcategoryRow: View {
    @Binding var subcategory: Subcategory
    var focusedSub: FocusState<Subcategory?>.Binding
    var body: some View {
        HStack {
            TextField("Beskrivning", text: $subcategory.name)
                .focused(focusedSub, equals: subcategory)
            Divider()
            TextField("kr", value: $subcategory.value, formatter: NumberFormatter())
                .focused(focusedSub, equals: subcategory)
                .fontWeight(.bold)
                .multilineTextAlignment(.trailing)
                .keyboardType(.numberPad)
        }
    }
}

struct PreviewContainer : View {
    @State
    private var row = Subcategory.example
    
    var body: some View {
        SubcategoryRow(subcategory: $row, focusedSub: FocusState<Subcategory?>().projectedValue)    }
}

struct SubCategoryRow_Previews: PreviewProvider {
    static var previews: some View {
            PreviewContainer()
    }
}
