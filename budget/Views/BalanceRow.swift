import SwiftUI
import CircularProgress

struct BalanceRow: View {
    
    @ScaledMetric var imageWidth: CGFloat = 40
    let balance: Balance
    var meterColor: Color {
        if balance.fraction <= 0
        {
            return Color.red
        }
        else if balance.fraction < 0.1
            {
            return Color.yellow
        }
        else if balance.fraction < 0.2
                    {
            return Color.orange
        }
        else if balance.fraction < 0.99 {
            return Color.green
        }
        else {
            return Color.blue
        }
    }
    var textColor: Color {
        if balance.income > 0 && balance.expenses < 0 && balance.absolute == 0 {
            return Color.yellow
        }
        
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
                HStack {
                    VStack(alignment: .leading, spacing: 15) {
                        Text("\(balance.absolute) kr")
                            .fontWeight(.bold)
                            .foregroundStyle(textColor)
                        /*ProgressView(
                         value: Double(balance.absolute), 
                         total: Double(balance.income)).padding(.vertical, 3)
                         .progressViewStyle(.linear)
                         .tint(meterColor)*/
                    }
                    Spacer()
                    CircularProgressView(
                        count: Int(balance.absolute), 
                        total: Int(balance.income), 
                        progress: Double(-balance.expenses) / Double(balance.income), 
                        fill: LinearGradient(gradient: Gradient(colors: [meterColor, meterColor]), startPoint: .leading, endPoint: .trailing), 
                        lineWidth: 7, 
                        showText: false).frame(width:40, height:40)
                        /*.overlay{
                            Image(systemName: "chevron.right")
                        }*/
                    
                }
            } icon: {
                Image(systemName: "scalemass.fill")
                    .foregroundStyle(Color.accentColor)
                    .padding(.trailing, 15)
            }
            .labelStyle(CustomLabelStyle())
        }//.badge(Text("\(Image(systemName: "chevron.right.circle"))"))
    }
}

struct BalanceRow_Previews: PreviewProvider {
    static var previews: some View {
        BalanceRow(balance: Balance(income: 30000, expenses: Category.example.sum))
    }
}
