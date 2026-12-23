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
}

/// Escher monochrome palette used by every artwork and the museum UI.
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
}
