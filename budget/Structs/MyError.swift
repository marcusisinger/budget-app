import SwiftUI

enum MyError: LocalizedError {
    
    case readfile
    
    var errorDescription: String? {
        switch self {
        case .readfile:
            return "Kunde ej importera"
        }
    }
    
    var errorMessage: String? {
        switch self {
        case .readfile:
            return "Den här filen stöds inte av appen."
        }
    }
}
