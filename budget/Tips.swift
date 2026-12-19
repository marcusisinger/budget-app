import SwiftUI
import TipKit

struct IconTip: Tip {
    /// Parameters-Rules
    @Parameter
    static var alreadyDiscovered: Bool = false
    
    var title: Text {
        Text("Välj en ikon")
    }
    
    var message: Text? {
        Text("Tryck här för att välja en lämplig ikon.")
    }
    
    var rules: [Rule] {
        [
            #Rule(Self.$alreadyDiscovered) { $0 == false }
        ]
    }
}



