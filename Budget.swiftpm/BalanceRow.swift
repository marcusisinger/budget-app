import SwiftUI

struct BalanceRow: View {
    
    @ScaledMetric var imageWidth: CGFloat = 40
    let balance: Balance
    var meterColor: Color {
        if balance.fraction < 0.1
            {
            return Color.red
        }
        else if balance.fraction < 0.2
                    {
            return Color.yellow
        }
        else {
            return Color.green
        }
    }
    var textColor: Color {
        if balance.absolute < 0
            {
            return Color.red
        }
        else {
            return Color.primary
        }
    }
    
    var body: some View {
        HStack {
            Label {
                VStack(alignment: .leading, spacing: 15) {
                    Text("\(balance.absolute) kr")
                        .fontWeight(.bold)
                        .foregroundStyle(textColor)
                    ProgressView(
                        value: Double(balance.absolute), 
                        total: Double(balance.income)).padding(.vertical, 3)
                    .progressViewStyle(.linear)
                    .tint(meterColor)
                }
            } icon: {
                Image(systemName: "scalemass.fill")
                    .foregroundStyle(Color.accentColor)
                    .padding(.trailing, 15)
            }
            .labelStyle(CustomLabelStyle())
        }
    }
}

struct BalanceRow_Previews: PreviewProvider {
    static var previews: some View {
        BalanceRow(balance: Balance(income: 30000, expenses: Category.example.sum))
    }
}
