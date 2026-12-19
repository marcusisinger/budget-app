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
    let balance: Balance?
    
    @State var filteredSubs: [String: Bool] = [:]
    @State var showBalance = false
    
    func binding(for key: String) -> Binding<Bool> {
        return Binding(get: {
            return self.filteredSubs[key] ?? false
        }, set: {
            self.filteredSubs[key] = $0
        })
    }
    
    var body: some View {
        if let cats = categories?.filter({$0.categoryType == .expense}), let balance = balance
        {
            let deduct = cats.reduce([Subcategory]()) { $0 + $1.subcategories}
                .filter({ 
                    filteredSubs[$0.name] ?? false 
                })
                .reduce(0) { $0 + $1.value }
            let chartCats = balance.absolute + deduct > 0 ? cats.sorted { $0.sum < $1.sum } + [Category(symbol: "banknote.fill", color: Color.secondary.rgbaColor, title: "Balans", subcategories:[Subcategory(name: "Kvar", value: balance.absolute + deduct)] , categoryType: .expense)]
            : cats.sorted { $0.sum < $1.sum }
            Chart(chartCats)
            { cat in
                let deductSingle = cat.subcategories
                    .filter({ 
                        filteredSubs[$0.name] ?? false 
                    })
                    .reduce(0) { $0 + $1.value }
                SectorMark(
                    angle: .value(
                        Text(verbatim: cat.title),
                        Double(abs(cat.sum + deductSingle))/Double(balance.income)
                    ),
                    innerRadius: .ratio(0.9),
                    angularInset: 2
                )
                .cornerRadius(3)
                .foregroundStyle(
                    Color(cat.color)
                )
            }
            .frame(height: 200)
            .chartLegend(.hidden)
            .padding(20)
            .chartBackground { proxy in 
                GeometryReader { geo in 
                    let frame = geo[proxy.plotFrame!]
                    VStack {
                        if !showBalance {
                            Text("Utgifter")
                                .font(.callout)
                            Text("\(cats.reduce(deduct) { $0 + ($1.sum)} ) kr")
                                .font(.title2.bold())
                        }
                        else {
                            Text("Balans")
                                .font(.callout)
                            Text("\( deduct + balance.absolute ) kr")
                                .font(.title2.bold())
                        }
                        
                    }
                    .position(x: frame.midX, y:frame.midY)
                }
            }
            List {
                ForEach(cats.sorted { $0.sum < $1.sum }) { cat in
                    Section(content: {
                        //CategoryRowSlim(category: cat, total: balance.income)
                        ForEach(cat.subcategories) { subcat in
                            SubcategoryRowSlim(
                                subcat: subcat, 
                                total: abs(balance.expenses), 
                                catTotal: cat.sum,
                                color: Color(cat.color),
                                hidden: binding(for: subcat.name)
                            )
                        }
                    },header: {
                        Label {
                            Text(cat.title)
                                .fontWeight(.bold)
                        } icon: {
                            Image(systemName: cat.symbol)
                                .foregroundStyle(Color(cat.color))
                                .padding(.trailing, 15)
                        }
                        .labelStyle(CustomLabelStyle())
                    })
                }
            }
            .onAppear {
                if let cats = categories {
                    for cat in cats {
                        for sub in cat.subcategories {
                            self.filteredSubs[sub.name] = false
                        }
                    }
                }
            }
            //.navigationTitle("Balans")
            //.navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem (placement: .topBarTrailing) {
                    Button {
                        showBalance.toggle()
                    } label: {
                        Image(systemName: "arrow.left.arrow.right")
                    }
                }
            }
        }
        
        if let subcats = category?.subcategories, let sum = category?.sum {
            Chart(subcats) { subcat in
                if sum == 0 {
                    RuleMark(y: .value("No visits", 0))
                }
                else
                {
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
}
struct PieChart_Previews: PreviewProvider {
    static var previews: some View {
        BalanceView(category: Category.example, categories: nil, balance: nil)
    }
}
