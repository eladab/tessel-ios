import GameCore
import SwiftUI

enum Palette {
    static let paper = Color(hex: 0xF4F0E8)
    static let paperDeep = Color(hex: 0xE7E0D4)
    static let stone = Color(hex: 0xDDD4C6)
    static let ink = Color(hex: 0x19191C)
    static let charcoal = Color(hex: 0x242428)
    static let warmGray = Color(hex: 0x9A9387)
    static let brass = Color(hex: 0xB8965A)
    static let muted = Color(hex: 0x6F695F)

    static let indigo = Color(hex: 0x4A5564)
    static let indigoWash = Color(hex: 0xC5CCD4)
    static let celadon = Color(hex: 0x7D8F7A)
    static let celadonWash = Color(hex: 0xD5DDD2)
    static let terracotta = Color(hex: 0x9A6A52)
    static let terracottaWash = Color(hex: 0xE4D2C6)
    static let ochre = Color(hex: 0xA68B58)
    static let ochreWash = Color(hex: 0xE6DCC4)
    static let plum = Color(hex: 0x6E6270)
    static let plumWash = Color(hex: 0xD9D2D8)

    static func color(_ ink: InkColor) -> Color {
        Color(red: ink.r, green: ink.g, blue: ink.b, opacity: ink.a)
    }

    /// Whisper of chapter color for the museum field. Foundation stays parchment.
    static func chapterWash(_ chapter: Int) -> Color {
        switch chapter {
        case 1: return ochreWash
        case 2: return indigoWash
        case 3: return terracottaWash
        case 4: return celadonWash
        default: return paperDeep
        }
    }

    static func chapterAccent(_ chapter: Int) -> Color {
        switch chapter {
        case 1: return ochre
        case 2: return indigo
        case 3: return terracotta
        case 4: return celadon
        default: return brass
        }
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
