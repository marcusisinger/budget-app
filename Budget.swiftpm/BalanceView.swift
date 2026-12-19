import SwiftUI
import Charts

struct Product: Identifiable {
    let id = UUID()
    let title: String
    let revenue: Double
}

struct BalanceView: View {
    @Environment(\.dismiss) private var dismiss
    let category: Category?
    let categories: [Category]? 
    
    var body: some View {
        if let cats = categories {
            Text("Utgifter").font(.title)
            Chart(cats) { cat in
                SectorMark(
                    angle: .value(
                        Text(verbatim: cat.title),
                        Double(abs(cat.sum))
                    ),
                    innerRadius: .ratio(0.8),
                    angularInset: 2
                )
                .cornerRadius(5)
                .foregroundStyle(
                    by: .value(
                        Text(verbatim: cat.title).font(/*@START_MENU_TOKEN@*/.title/*@END_MENU_TOKEN@*/),
                        cat.title
                    )
                )                
            }
            .padding(20)
            .chartBackground { proxy in 
                GeometryReader { geo in 
                    let frame = geo[proxy.plotFrame!]
                    VStack {
                        Text("Totalt")
                            .font(.callout)
                        Text("\(categories!.reduce(0) { $0 + abs($1.sum)} ) kr")
                            .font(.title2.bold())
                    }
                    .position(x: frame.midX, y:frame.midY)
                }
            }
        }
        
        if let subcats = category?.subcategories, let sum = category?.sum {
            Chart(subcats) { subcat in
                SectorMark(
                    angle: .value(
                        Text(verbatim: subcat.name),
                        Double(abs(subcat.value)) / Double(abs(sum))
                    ),
                    //innerRadius: .ratio(0.6),
                    angularInset: 1
                )
                .cornerRadius(3)
                .foregroundStyle(
                    by: .value(
                        Text(verbatim: subcat.name).font(/*@START_MENU_TOKEN@*/.title/*@END_MENU_TOKEN@*/),
                        subcat.name
                    )
                )                
            }
        }
        
    }
}

struct PieChart_Previews: PreviewProvider {
    static var previews: some View {
        BalanceView(category: Category.example, categories: nil)
    }
}
