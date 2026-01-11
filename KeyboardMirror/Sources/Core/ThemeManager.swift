import SwiftUI
import Combine

enum AppSkin: String, CaseIterable, Identifiable {
    case standard
    case grayscale
    case fire
    case vaporwave
    case rainbow
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .standard: return "Standard (Rainbow)"
        case .grayscale: return "Grayscale"
        case .fire: return "Fire"
        case .vaporwave: return "Vaporwave"
        case .rainbow: return "Rainbow (Custom)"
        }
    }
}

class ThemeManager: ObservableObject {
    static let shared = ThemeManager()
    
    @AppStorage("selectedSkin") var currentSkin: AppSkin = .standard
    
    private init() {
        // Listen for "Magic Word" notifications
        NotificationCenter.default.addObserver(self, selector: #selector(cycleSkin), name: NSNotification.Name("ToggleTheme"), object: nil)
    }
    
    @objc func cycleSkin() {
        let all = AppSkin.allCases
        if let idx = all.firstIndex(of: currentSkin) {
            let nextIdx = (idx + 1) % all.count
            currentSkin = all[nextIdx]
        }
    }
    
    func color(for keyCode: Int, finger: FingerColor) -> Color {
        switch currentSkin {
        case .standard:
            return finger.color
            
        case .grayscale:
            switch finger {
            case .pinky: return Color(white: 0.3)
            case .ring: return Color(white: 0.4)
            case .middle: return Color(white: 0.5)
            case .indexLeft, .indexRight: return Color(white: 0.6)
            case .space: return Color(white: 0.7)
            }
            
        case .fire:
            // Gradient from Yellow (Index) to Red (Pinky)
            switch finger {
            case .indexLeft, .indexRight: return Color.yellow
            case .middle: return Color.orange
            case .ring: return Color.red
            case .pinky: return Color(red: 0.5, green: 0, blue: 0) // Deep red
            case .space: return Color.orange
            }
            
        case .vaporwave:
            // Cyan -> Pink -> Purple
            switch finger {
            case .indexLeft, .indexRight: return Color(red: 0.0, green: 1.0, blue: 0.8) // Teal
            case .middle: return Color(red: 1.0, green: 0.4, blue: 0.8) // Hot Pink
            case .ring: return Color(red: 0.8, green: 0.2, blue: 1.0) // Purple
            case .pinky: return Color(red: 0.4, green: 0.0, blue: 0.8) // Deep Purple
            case .space: return Color.cyan
            }
            
        case .rainbow:
            // Custom User Rainbow
            // Bottom Row (Charcoal): 63, 59, 58, 55, 49(Space), 54, 61, 123, 126, 125, 124
            let bottomRow = [63, 59, 58, 55, 49, 54, 61, 123, 126, 125, 124]
            if bottomRow.contains(keyCode) {
                return Color(white: 0.2) // Charcoal
            }
            
            // Red Column (Tab, Q, A, Z, `, 1, Caps, Shift-L)
            let redKeys = [48, 12, 0, 6, 50, 18, 57, 56]
            if redKeys.contains(keyCode) { return Color(red: 1.0, green: 0.4, blue: 0.4) }
            
            // Orange Column (W, S, X, 2)
            let orangeKeys = [13, 1, 7, 19]
            if orangeKeys.contains(keyCode) { return Color.orange }
            
            // Yellow Column (E, D, C, 3)
            let yellowKeys = [14, 2, 8, 20]
            if yellowKeys.contains(keyCode) { return Color.yellow }
            
            // Green Column (R, T, F, G, V, B, 4, 5)
            let greenKeys = [15, 17, 3, 5, 9, 11, 21, 23]
            if greenKeys.contains(keyCode) { return Color.green }
            
            // Sky Blue Column (Y, U, H, J, N, M, 6, 7)
            let blueKeys = [16, 32, 4, 38, 45, 46, 22, 26]
            if blueKeys.contains(keyCode) { return Color.cyan }
            
            // Purple Column (I, K, ,, 8)
            let purpleKeys = [34, 40, 43, 28]
            if purpleKeys.contains(keyCode) { return Color.purple }
            
            // Hot Pink Column (O, L, ., 9)
            let pinkKeys = [31, 37, 47, 25]
            if pinkKeys.contains(keyCode) { return Color(red: 1.0, green: 0.0, blue: 0.5) } // Hot Pink
            
            // Red Right Side (P, ;, /, 0, -, =, [, ], \, Backspace, Enter, Shift-R)
            // Default rest to Red
             return Color(red: 1.0, green: 0.4, blue: 0.4)
        }
    }
}
