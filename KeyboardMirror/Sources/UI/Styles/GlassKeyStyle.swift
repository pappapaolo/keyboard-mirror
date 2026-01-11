import SwiftUI

struct GlassKeyModifier: ViewModifier {
    let color: Color
    let isPressed: Bool
    
    func body(content: Content) -> some View {
        content
            .background(
                ZStack {
                    // 1. High-Performance Native Glass Base
                    // We use ultraThinMaterial heavily saturated with the key color
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(color.opacity(isPressed ? 0.8 : 0.5)) // Super Saturated
                        .background(.ultraThinMaterial) // The "Liquid"
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    
                    // 2. Crisp Rim Light (No Blurs) - Pure vector stroke
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [.white.opacity(0.6), .white.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                }
            )
            // Pressed State: Snappy physical response
            .scaleEffect(isPressed ? 0.96 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: isPressed)
    }
}

struct HDRTextStyle: ViewModifier {
    let isPressed: Bool
    
    func body(content: Content) -> some View {
        content
            // Idle Glow (Subtle HDR bloom)
            .shadow(color: .white.opacity(0.4), radius: 3, x: 0, y: 0)
            // Active Surge (Bright Flare on Press)
            .shadow(color: .white.opacity(isPressed ? 0.9 : 0.0), radius: isPressed ? 10 : 0, x: 0, y: 0)
            .scaleEffect(isPressed ? 1.1 : 1.0)
            .brightness(isPressed ? 0.2 : 0.0)
            .foregroundColor(.white)
            .animation(.easeInOut(duration: 0.1), value: isPressed)
    }
}

extension View {
    func glassKey(color: Color, isPressed: Bool) -> some View {
        self.modifier(GlassKeyModifier(color: color, isPressed: isPressed))
    }
    
    func hdrText(isPressed: Bool) -> some View {
        self.modifier(HDRTextStyle(isPressed: isPressed))
    }
}
