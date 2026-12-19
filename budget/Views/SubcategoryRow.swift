import SwiftUI
import Combine
import CircularProgress

struct SubcategoryRow: View {    
    @Binding var subcategory: Subcategory
    var focusedSub: FocusState<Subcategory?>.Binding
    var body: some View {
        HStack {
            /*
            Button {
                subcategory.hidden.toggle()
            } label: {
                Image(systemName: subcategory.hidden ? "circle" : "circle.fill").foregroundStyle(.foreground)
            }
            Divider()
             */
            TextField("Beskrivning", text: $subcategory.name)
                .focused(focusedSub, equals: subcategory)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
                .submitLabel(.done)
            //Divider()
            TextField("kr", value: $subcategory.value, format: .number)
                .focused(focusedSub, equals: subcategory)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
                .keyboardType(.numbersAndPunctuation)
                .submitLabel(.done)
            //Spacer()
            Text("kr").font(.footnote).bold()
        }.alignmentGuide(.listRowSeparatorLeading) { _ in 0 }

    }
}

struct SubcategoryRowSlim: View {
        
    let subcat: Subcategory
    let total: Int
    let catTotal: Int
    let color: Color
    @Binding var hidden: Bool
    
    var body: some View {
        let partTotal = Double(abs(subcat.value)) / Double(total)
        let partCat = Double(abs(subcat.value)) / Double(abs(catTotal))

        HStack {
            Button {
                hidden.toggle()
            } label: {
                Image(systemName: hidden ? "square" : "checkmark.square").foregroundStyle(.foreground)
            }
            Divider()
            Text(subcat.name)
                    .fontWeight(.bold)
            Spacer()
            //Text("\( Int(round(sum) )) %")
            //ProgressView(value: sum, total: 100).padding(.horizontal, 30)
            
            CircularProgressView(count: Int(partCat), total: catTotal, progress: partCat, fill: LinearGradient(gradient: Gradient(colors: [color, color]), startPoint: .leading, endPoint: .trailing), lineWidth: 5, showText: false).frame(width:20, height:20).padding(.horizontal, 5)
            
            CircularProgressView(count: Int(partTotal), total: total, progress: partTotal, fill: LinearGradient(gradient: Gradient(colors: [Color.primary, Color.primary]), startPoint: .leading, endPoint: .trailing), lineWidth: 5, showText: false).frame(width:20, height:20)
        }
        //.badge( "\( Int(round(sum) )) %")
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
