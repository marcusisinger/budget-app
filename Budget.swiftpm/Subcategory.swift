import SwiftUI

struct Subcategory: Identifiable, Hashable, Codable {
    var id = UUID()
    var name: String    
    var value: Int
    
    static var example = Subcategory(
        name: "Ränta",
        value: -3000
    )
    
}
