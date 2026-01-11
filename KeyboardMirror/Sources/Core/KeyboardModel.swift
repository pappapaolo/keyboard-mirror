import SwiftUI

enum FingerColor {
    case pinky, ring, middle, indexLeft, indexRight, space
    
    var color: Color {
        switch self {
        case .pinky: return Theme.pinky
        case .ring: return Theme.ring
        case .middle: return Theme.middle
        case .indexLeft: return Theme.indexLeft
        case .indexRight: return Theme.indexRight
        case .space: return Theme.space
        }
    }
}

struct KeyModel: Identifiable {
    let id = UUID()
    let label: String
    let keyCode: Int // CGKeyCode
    let widthWeight: CGFloat
    let finger: FingerColor
}

enum KeyUnit: Identifiable {
    case single(KeyModel)
    case stacked(top: KeyModel, bottom: KeyModel)
    
    var id: UUID {
        switch self {
        case .single(let k): return k.id
        case .stacked(let t, _): return t.id // Use top key ID for unit identity
        }
    }
    
    var widthWeight: CGFloat {
        switch self {
        case .single(let k): return k.widthWeight
        case .stacked(let k, _): return k.widthWeight
        }
    }
}

struct RowModel: Identifiable {
    let id = UUID()
    let keys: [KeyUnit]
}

class KeyboardData {
    // Standard ANSI 15u Layout
    static let rows: [RowModel] = [
        // Row 1: 13 keys x 1u + Backspace (2u) = 15u
        RowModel(keys: [
            .single(KeyModel(label: "§", keyCode: 10, widthWeight: 1.0, finger: .pinky)),
            .single(KeyModel(label: "1", keyCode: 18, widthWeight: 1.0, finger: .pinky)),
            .single(KeyModel(label: "2", keyCode: 19, widthWeight: 1.0, finger: .ring)),
            .single(KeyModel(label: "3", keyCode: 20, widthWeight: 1.0, finger: .middle)),
            .single(KeyModel(label: "4", keyCode: 21, widthWeight: 1.0, finger: .indexLeft)),
            .single(KeyModel(label: "5", keyCode: 23, widthWeight: 1.0, finger: .indexLeft)),
            .single(KeyModel(label: "6", keyCode: 22, widthWeight: 1.0, finger: .indexRight)),
            .single(KeyModel(label: "7", keyCode: 26, widthWeight: 1.0, finger: .indexRight)),
            .single(KeyModel(label: "8", keyCode: 28, widthWeight: 1.0, finger: .middle)),
            .single(KeyModel(label: "9", keyCode: 25, widthWeight: 1.0, finger: .ring)),
            .single(KeyModel(label: "0", keyCode: 29, widthWeight: 1.0, finger: .pinky)),
            .single(KeyModel(label: "-", keyCode: 27, widthWeight: 1.0, finger: .pinky)),
            .single(KeyModel(label: "=", keyCode: 24, widthWeight: 1.0, finger: .pinky)),
            .single(KeyModel(label: "⌫", keyCode: 51, widthWeight: 2.0, finger: .pinky))
        ]),
        // Row 2: Tab (1.5) + Q..P (10) + [ (1) + ] (1) + \ (1.5) = 15u
        RowModel(keys: [
            .single(KeyModel(label: "⇥", keyCode: 48, widthWeight: 1.5, finger: .pinky)),
            .single(KeyModel(label: "Q", keyCode: 12, widthWeight: 1.0, finger: .pinky)),
            .single(KeyModel(label: "W", keyCode: 13, widthWeight: 1.0, finger: .ring)),
            .single(KeyModel(label: "E", keyCode: 14, widthWeight: 1.0, finger: .middle)),
            .single(KeyModel(label: "R", keyCode: 15, widthWeight: 1.0, finger: .indexLeft)),
            .single(KeyModel(label: "T", keyCode: 17, widthWeight: 1.0, finger: .indexLeft)),
            .single(KeyModel(label: "Y", keyCode: 16, widthWeight: 1.0, finger: .indexRight)),
            .single(KeyModel(label: "U", keyCode: 32, widthWeight: 1.0, finger: .indexRight)),
            .single(KeyModel(label: "I", keyCode: 34, widthWeight: 1.0, finger: .middle)),
            .single(KeyModel(label: "O", keyCode: 31, widthWeight: 1.0, finger: .ring)),
            .single(KeyModel(label: "P", keyCode: 35, widthWeight: 1.0, finger: .pinky)),
            .single(KeyModel(label: "[", keyCode: 33, widthWeight: 1.0, finger: .pinky)),
            .single(KeyModel(label: "]", keyCode: 30, widthWeight: 1.0, finger: .pinky)),
            .single(KeyModel(label: "\\", keyCode: 42, widthWeight: 1.5, finger: .pinky))
        ]),
        // Row 3: Caps (1.75) + A..L (9) + ; (1) + ' (1) + Enter (2.25) = 15u
        RowModel(keys: [
            .single(KeyModel(label: "⇪", keyCode: 57, widthWeight: 1.75, finger: .pinky)),
            .single(KeyModel(label: "A", keyCode: 0, widthWeight: 1.0, finger: .pinky)),
            .single(KeyModel(label: "S", keyCode: 1, widthWeight: 1.0, finger: .ring)),
            .single(KeyModel(label: "D", keyCode: 2, widthWeight: 1.0, finger: .middle)),
            .single(KeyModel(label: "F", keyCode: 3, widthWeight: 1.0, finger: .indexLeft)),
            .single(KeyModel(label: "G", keyCode: 5, widthWeight: 1.0, finger: .indexLeft)),
            .single(KeyModel(label: "H", keyCode: 4, widthWeight: 1.0, finger: .indexRight)),
            .single(KeyModel(label: "J", keyCode: 38, widthWeight: 1.0, finger: .indexRight)),
            .single(KeyModel(label: "K", keyCode: 40, widthWeight: 1.0, finger: .middle)),
            .single(KeyModel(label: "L", keyCode: 37, widthWeight: 1.0, finger: .ring)),
            .single(KeyModel(label: ";", keyCode: 41, widthWeight: 1.0, finger: .pinky)),
            .single(KeyModel(label: "'", keyCode: 39, widthWeight: 1.0, finger: .pinky)),
            .single(KeyModel(label: "⏎", keyCode: 36, widthWeight: 2.25, finger: .pinky))
        ]),
        // Row 4: Shift (2.25) + Z..M (7) + , (1) + . (1) + / (1) + Shift (2.75) = 15u
        RowModel(keys: [
            .single(KeyModel(label: "⇧", keyCode: 56, widthWeight: 2.25, finger: .pinky)),
            .single(KeyModel(label: "Z", keyCode: 6, widthWeight: 1.0, finger: .pinky)),
            .single(KeyModel(label: "X", keyCode: 7, widthWeight: 1.0, finger: .ring)),
            .single(KeyModel(label: "C", keyCode: 8, widthWeight: 1.0, finger: .middle)),
            .single(KeyModel(label: "V", keyCode: 9, widthWeight: 1.0, finger: .indexLeft)),
            .single(KeyModel(label: "B", keyCode: 11, widthWeight: 1.0, finger: .indexLeft)),
            .single(KeyModel(label: "N", keyCode: 45, widthWeight: 1.0, finger: .indexRight)),
            .single(KeyModel(label: "M", keyCode: 46, widthWeight: 1.0, finger: .indexRight)),
            .single(KeyModel(label: ",", keyCode: 43, widthWeight: 1.0, finger: .middle)),
            .single(KeyModel(label: ".", keyCode: 47, widthWeight: 1.0, finger: .ring)),
            .single(KeyModel(label: "/", keyCode: 44, widthWeight: 1.0, finger: .pinky)),
            .single(KeyModel(label: "⇧", keyCode: 60, widthWeight: 2.75, finger: .pinky)),
        ]),
        // Row 5: Fn(1) + Ctrl(1) + Opt(1) + Cmd(1.25) + Space(5.75) + Cmd(1) + Opt(1) + Arr(3) = 15
        RowModel(keys: [
            .single(KeyModel(label: "Fn", keyCode: 63, widthWeight: 1.0, finger: .pinky)),
            .single(KeyModel(label: "⌃", keyCode: 59, widthWeight: 1.0, finger: .pinky)),
            .single(KeyModel(label: "⌥", keyCode: 58, widthWeight: 1.0, finger: .pinky)),
            .single(KeyModel(label: "⌘", keyCode: 55, widthWeight: 1.25, finger: .pinky)),
            .single(KeyModel(label: "", keyCode: 49, widthWeight: 5.75, finger: .space)),
            .single(KeyModel(label: "⌘", keyCode: 54, widthWeight: 1.0, finger: .pinky)),
            .single(KeyModel(label: "⌥", keyCode: 61, widthWeight: 1.0, finger: .pinky)),
            .single(KeyModel(label: "◀", keyCode: 123, widthWeight: 1.0, finger: .pinky)),
            .stacked(
                top: KeyModel(label: "▲", keyCode: 126, widthWeight: 1.0, finger: .pinky),
                bottom: KeyModel(label: "▼", keyCode: 125, widthWeight: 1.0, finger: .pinky)
            ),
            .single(KeyModel(label: "▶", keyCode: 124, widthWeight: 1.0, finger: .pinky))
        ])
    ]
}
