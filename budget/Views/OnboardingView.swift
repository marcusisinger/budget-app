import SwiftUI

enum OnboardingType {
    case start
} 

struct OnboardingViewModel {
    let title: String
    let items: [OnboardingItem]
    let topText: String? 
    let bottomText: String?
    let buttonLabel: String
    
    init(type: OnboardingType) {
        switch type {
        case .start:
            // Same
            title = "Välkommen"
            topText = nil
            items = [
                OnboardingItem(image: "house.fill", text: "En budget är ett bra verktyg för att planera sin ekonomi och få kontroll över var pengarna tar vägen. Skapa en månadsbudget för ditt hushåll tex.", accentColor: Color.blue), 
                OnboardingItem(image: "hammer.fill", text: "Identifiera alla fasta kostnader och sedan de rörliga. Se till att lämna lite plats för oväntade utgifter", accentColor: Color.yellow),
                OnboardingItem(image: "building.columns", text: "En hushållsbudget bör även innehålla ett sparande, gärna 10% av inkomsten eller mer", accentColor: Color.pink),                OnboardingItem(image: "party.popper", text: "Du kan gärna använda appen för att skapa en budget för ett bröllop eller annat större evenemang också!", accentColor: Color.green)
            ]
            bottomText = nil
            buttonLabel = "Börja"
        }
    }
}

struct OnboardingItem {
    let id = UUID()
    let image: String
    let text: String
    let accentColor: Color
}

struct OnboardingListView: View {
    let items: [OnboardingItem]
    
    var body: some View {
        VStack(alignment: .leading) {
            ForEach(items, id: \.id) { item in
                HStack(alignment: .center) {
                    Image(systemName: item.image)
                        .foregroundColor(item.accentColor)
                        .padding()
                        .font(.title)
                        .frame(width: 60)
                    //.accessibility(hidden: true)
                    Text(item.text)
                        .font(.headline)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }.padding([.leading, .trailing, .bottom])
        }
    }
}

struct OnboardingView: View {
    let model: OnboardingViewModel
    @Binding var dismissal: Bool
    
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .edgesIgnoringSafeArea(.all)
            VStack {
                Text(model.title)
                    .font(.largeTitle)
                    .bold()
                    .padding(.top, 20)
                GeometryReader { geo in
                    ScrollView {
                        VStack {
                            if let extraText = model.topText {
                                Text(extraText)
                                    .font(.headline)
                                    .padding([.leading, .trailing, .bottom])
                                    .multilineTextAlignment(.leading)
                            }
                            OnboardingListView(items: model.items)
                            if let extraText = model.bottomText {
                                Text(extraText)
                                    .font(.headline)
                                    .padding([.leading, .trailing, .bottom])
                                    .multilineTextAlignment(.leading)
                            }
                        }
                        .frame(minHeight: geo.size.height)
                        .frame(width: geo.size.width)
                    }
                }
                Button(action: {
                    print("dismissing")
                    dismissal = false
                }, label: {
                    Text(model.buttonLabel).fontWeight(.bold).padding()
                })
                .background(Color(.systemBlue))
                .cornerRadius(15)
                .accentColor(.white)
                .padding([.bottom, .leading, .trailing])
            }
        }
    }
}

struct OnboardingStart_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingView(model: OnboardingViewModel(type: .start), dismissal: .constant(false))
    }
}
