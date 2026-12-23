import GameCore
import SwiftUI

enum Palette {
    static let paper = Color(hex: 0xF4F0E8)
    static let paperDeep = Color(hex: 0xE7E0D4)
    static let ink = Color(hex: 0x19191C)
    static let charcoal = Color(hex: 0x242428)
    static let warmGray = Color(hex: 0x9A9387)
    static let brass = Color(hex: 0xB8965A)
    static let muted = Color(hex: 0x6F695F)

    static func color(_ ink: InkColor) -> Color {
        Color(red: ink.r, green: ink.g, blue: ink.b, opacity: ink.a)
    }
}

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: alpha
        )
    }
}
