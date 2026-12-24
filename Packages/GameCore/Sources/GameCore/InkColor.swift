import Foundation

/// Linear-ish sRGB token. GameCore never imports UI frameworks.
public struct InkColor: Equatable, Hashable, Sendable {
    public var r: Double
    public var g: Double
    public var b: Double
    public var a: Double

    public init(r: Double, g: Double, b: Double, a: Double = 1) {
        self.r = r
        self.g = g
        self.b = b
        self.a = a
    }

    public init(hex: UInt32, alpha: Double = 1) {
        self.r = Double((hex >> 16) & 0xFF) / 255
        self.g = Double((hex >> 8) & 0xFF) / 255
        self.b = Double(hex & 0xFF) / 255
        self.a = alpha
    }

    public func quantized(steps: Int = 24) -> InkColor {
        func q(_ value: Double) -> Double {
            (value * Double(steps)).rounded() / Double(steps)
        }
        return InkColor(r: q(r), g: q(g), b: q(b), a: q(a))
    }

    public func distance(to other: InkColor) -> Double {
        let dr = r - other.r
        let dg = g - other.g
        let db = b - other.b
        return (dr * dr + dg * dg + db * db).squareRoot()
    }

    /// Linear blend toward `other`. `amount` is clamped to `0...1`.
    public func mixed(with other: InkColor, amount: Double) -> InkColor {
        let t = min(1, max(0, amount))
        return InkColor(
            r: r + (other.r - r) * t,
            g: g + (other.g - g) * t,
            b: b + (other.b - b) * t,
            a: a + (other.a - a) * t
        )
    }

    /// True when the token sits outside the warm ivory / sumi / stone family.
    public var isAccent: Bool {
        let foundation = [
            EscherInk.paper, EscherInk.paperDeep, EscherInk.top, EscherInk.topWarm,
            EscherInk.left, EscherInk.leftDeep, EscherInk.right, EscherInk.charcoal,
            EscherInk.outline, EscherInk.well, EscherInk.recess
        ]
        return foundation.allSatisfy { distance(to: $0) > 0.04 }
    }
}

/// Escher print palette: warm parchment foundation plus restrained woodblock accents.
public enum EscherInk {
    public static let paper = InkColor(hex: 0xF4F0E8)
    public static let paperDeep = InkColor(hex: 0xE7E0D4)
    public static let top = InkColor(hex: 0xFAF7F0)
    public static let topWarm = InkColor(hex: 0xEDE7DC)
    public static let left = InkColor(hex: 0x9A9387)
    public static let leftDeep = InkColor(hex: 0x857E73)
    public static let right = InkColor(hex: 0x242428)
    public static let charcoal = InkColor(hex: 0x19191C)
    public static let outline = InkColor(hex: 0x19191C)
    public static let brass = InkColor(hex: 0xB8965A)
    public static let well = InkColor(hex: 0x2C2C30)
    public static let recess = InkColor(hex: 0x6F695F)

    /// Desaturated Prussian / slate indigo for water, night sky, and cool shadows.
    public static let indigo = InkColor(hex: 0x4A5564)
    public static let indigoDeep = InkColor(hex: 0x343C48)
    public static let indigoWash = InkColor(hex: 0xC5CCD4)
    /// Soft celadon / sage for lotus, scales, and garden stone.
    public static let celadon = InkColor(hex: 0x7D8F7A)
    public static let celadonWash = InkColor(hex: 0xD5DDD2)
    /// Warm terracotta / burnt sienna for fins, clay, and reptile hide.
    public static let terracotta = InkColor(hex: 0x9A6A52)
    public static let terracottaWash = InkColor(hex: 0xE4D2C6)
    /// Dusty ochre / antique gold for solve glow and sunlit planes.
    public static let ochre = InkColor(hex: 0xA68B58)
    public static let ochreWash = InkColor(hex: 0xE6DCC4)
    /// Misty plum-gray for nocturne wings and dusk.
    public static let plum = InkColor(hex: 0x6E6270)
    public static let plumWash = InkColor(hex: 0xD9D2D8)
}
