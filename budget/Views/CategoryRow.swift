import SwiftUI

struct CategoryRow: View {
    
    @ScaledMetric var imageWidth: CGFloat = 40
    
    let category: Category
    
    var body: some View {
        HStack {
            Label {
                VStack(alignment: .leading, spacing: 5) {
                    Text(category.title)
                        .fontWeight(.bold)
                    
                    Text(category.subcategories.reduce(""){ $0 + ($0.isEmpty ? "" : ", ") + $1.name })
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            } icon: {
                Image(systemName: category.symbol)
                    .foregroundStyle(Color(category.color))
                    .padding(.trailing, 15)
            }
            .labelStyle(CustomLabelStyle())
            
        }
        .badge(Text(category.sum, format: .number.sign(strategy: .always())))
    }
}

struct CategoryRowSlim: View {
    
    @ScaledMetric var imageWidth: CGFloat = 40
    
    let category: Category
    let total: Int
    
    var body: some View {
        let sum = 100.0*Double(abs(category.sum)) / Double(total)
        HStack {
            Label {
                Text(category.title)
                        .fontWeight(.bold)
                Spacer()
                ProgressView(value: sum, total: 100).padding(.horizontal, 30)
            } icon: {
                Image(systemName: category.symbol)
                    .foregroundStyle(Color(category.color))
                    .padding(.trailing, 15)
            }
            .labelStyle(CustomLabelStyle())
        }
        .badge( "\( Int(round(sum) )) %")
    }
}

struct CategoryRow_Previews: PreviewProvider {
    static var previews: some View {
        CategoryRow(category: Category.example)
    }
}
