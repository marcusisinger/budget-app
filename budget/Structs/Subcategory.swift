import SwiftUI

struct Subcategory: Identifiable, Hashable, Codable {
    var id = UUID()
    var name: String    
    var value: Int
    //var hidden: Bool = false
    
    static var example = Subcategory(
        name: "Ränta",
        value: 3000
    )
    
    static func getRandomDescription() -> String {
        if let random = descriptions.randomElement() {
            return random
        } else {
            return "Beskrivning"
        }
    }
    
    static var descriptions = [
    "Hemförsäkring",
    "Livsmedel",
    "Sparkonto",
    "Månadspeng",
    "Kläder",
    "Hundförsäkring",
    "Buffert",
    "Hyra",
    "Brf avgift"
    ]
    
}
