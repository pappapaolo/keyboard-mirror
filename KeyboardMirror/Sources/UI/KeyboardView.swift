import SwiftUI

struct KeyboardView: View {
    let rows = KeyboardData.rows
    
    @StateObject private var monitor = KeyboardMonitor()
    
    var body: some View {
        GeometryReader { geo in
            // Standard constants
            let gap: CGFloat = 6.0
            let padding: CGFloat = 12.0 
            
            VStack(spacing: gap) {
                ForEach(rows) { row in
                    // Calculate Unit Size Per Row for Perfect Alignment
                    let totalGapWidth = CGFloat(row.keys.count - 1) * gap
                    let availableWidth = geo.size.width - (padding * 2) - totalGapWidth
                    let weightSum = row.keys.reduce(0.0) { $0 + $1.widthWeight }
                    let rowUnit = availableWidth / max(weightSum, 1.0)
                    
                    HStack(spacing: gap) {
                        ForEach(row.keys) { unit in
                            switch unit {
                            case .single(let key):
                                KeyView(key: key, isPressed: isKeyPressed(key))
                                    .frame(width: rowUnit * key.widthWeight, height: rowUnit)
                                
                            case .stacked(let topKey, let bottomKey):
                                let halfHeight = (rowUnit - gap) / 2
                                VStack(spacing: gap) {
                                    KeyView(key: topKey, isPressed: isKeyPressed(topKey))
                                        .frame(width: rowUnit * topKey.widthWeight, height: halfHeight)
                                    KeyView(key: bottomKey, isPressed: isKeyPressed(bottomKey))
                                        .frame(width: rowUnit * bottomKey.widthWeight, height: halfHeight)
                                }
                                .frame(width: rowUnit * topKey.widthWeight, height: rowUnit)
                            }
                        }
                    }
                }
            }
            .padding(padding) // Uniform padding
            .frame(width: geo.size.width, height: geo.size.height) // Center in window
        }
    }
    
    func isKeyPressed(_ key: KeyModel) -> Bool {
        return monitor.pressedKeys.contains(key.keyCode)
    }
}

struct KeyView: View {
    let key: KeyModel
    let isPressed: Bool
    @ObservedObject var themeManager = ThemeManager.shared
    
    var body: some View {
        VStack(spacing: 0) {
            Text(key.label)
                .font(.system(size: 16, weight: .regular))
                .minimumScaleFactor(0.4)
                .hdrText(isPressed: isPressed) // Apply HDR Glow
        }
        .padding(4)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .glassKey(color: themeManager.color(for: key.keyCode, finger: key.finger), isPressed: isPressed) // Apply 3D Glass Effect
    }
}



extension View {
    func itemCornerRadius(_ radius: CGFloat) -> some View {
        self.clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
    }
}
