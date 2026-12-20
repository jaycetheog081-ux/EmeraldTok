//
//  ETKData.swift
//  EmeraldTok — shared palette, lookup tables and hex helpers for the IPA.
//

import SwiftUI
import UIKit

enum ETKPalette {
    static let background = Color(red: 7 / 255, green: 27 / 255, blue: 24 / 255)
    static let backgroundDeep = Color(red: 4 / 255, green: 16 / 255, blue: 14 / 255)
    static let card = Color(red: 12 / 255, green: 39 / 255, blue: 34 / 255)
    static let surface = Color(red: 8 / 255, green: 27 / 255, blue: 23 / 255)
    static let border = Color(red: 30 / 255, green: 90 / 255, blue: 76 / 255)
    static let accent = Color(red: 82 / 255, green: 242 / 255, blue: 166 / 255)
    static let accentSoft = Color(red: 156 / 255, green: 247 / 255, blue: 208 / 255)
    static let text = Color(red: 233 / 255, green: 255 / 255, blue: 246 / 255)
    static let secondary = Color(red: 147 / 255, green: 189 / 255, blue: 176 / 255)
    static let smoke = Color(red: 94 / 255, green: 132 / 255, blue: 121 / 255)
    static let warning = Color(red: 255 / 255, green: 200 / 255, blue: 87 / 255)
    static let danger = Color(red: 255 / 255, green: 112 / 255, blue: 112 / 255)

    static let accentGradient = LinearGradient(
        colors: [accentSoft, accent, Color(red: 30 / 255, green: 185 / 255, blue: 128 / 255)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

func ETKColor(hex: String) -> Color {
    let rgb = ETKRGB(hex: hex)
    guard let rgb else { return ETKPalette.accent }
    return Color(red: rgb.r, green: rgb.g, blue: rgb.b)
}

struct ETKRGB {
    let r: Double
    let g: Double
    let b: Double

    init?(hex: String) {
        var cleaned = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if cleaned.hasPrefix("#") { cleaned.removeFirst() }
        if cleaned.count == 3 {
            cleaned = cleaned.map { "\($0)\($0)" }.joined()
        }
        guard cleaned.count == 6, let value = UInt32(cleaned, radix: 16) else { return nil }
        r = Double((value >> 16) & 0xFF) / 255.0
        g = Double((value >> 8) & 0xFF) / 255.0
        b = Double(value & 0xFF) / 255.0
    }
}

/// Returns "#RRGGBB" when valid, nil otherwise.
func ETKNormalizeHex(_ hex: String) -> String? {
    guard let rgb = ETKRGB(hex: hex) else { return nil }
    return String(format: "#%02X%02X%02X",
                  Int((rgb.r * 255.0).rounded()),
                  Int((rgb.g * 255.0).rounded()),
                  Int((rgb.b * 255.0).rounded()))
}

struct ETKFontChoice: Identifiable, Hashable {
    let title: String
    let regular: String
    let bold: String
    var id: String { title }

    func font(size: CGFloat, bold isBold: Bool, scale: Double = 1.0) -> Font {
        let scaled = max(8.0, size * scale)
        let psName = isBold ? bold : regular
        if psName.isEmpty || title == "System (SF)" {
            return .system(size: scaled, weight: isBold ? .bold : .regular)
        }
        return .custom(psName, fixedSize: scaled)
    }
}

struct ETKRegion: Identifiable, Hashable {
    let code: String
    let name: String
    var id: String { code }
}

struct ETKColorPreset: Identifiable, Hashable {
    let name: String
    let hex: String
    var id: String { hex }
}

enum ETKData {
    static let fonts: [ETKFontChoice] = [
        ETKFontChoice(title: "System (SF)", regular: "", bold: ""),
        ETKFontChoice(title: "Avenir Next", regular: "AvenirNext-Regular", bold: "AvenirNext-DemiBold"),
        ETKFontChoice(title: "Futura", regular: "Futura-Medium", bold: "Futura-Bold"),
        ETKFontChoice(title: "Helvetica Neue", regular: "HelveticaNeue", bold: "HelveticaNeue-Bold"),
        ETKFontChoice(title: "Menlo", regular: "Menlo-Regular", bold: "Menlo-Bold"),
        ETKFontChoice(title: "Courier New", regular: "CourierNewPSMT", bold: "CourierNewPS-BoldMT"),
        ETKFontChoice(title: "Georgia", regular: "Georgia", bold: "Georgia-Bold"),
        ETKFontChoice(title: "Chalkboard SE", regular: "ChalkboardSE-Regular", bold: "ChalkboardSE-Bold"),
        ETKFontChoice(title: "Marker Felt", regular: "MarkerFelt-Thin", bold: "MarkerFelt-Wide"),
        ETKFontChoice(title: "Noteworthy", regular: "Noteworthy-Light", bold: "Noteworthy-Bold"),
        ETKFontChoice(title: "Papyrus", regular: "Papyrus", bold: "Papyrus"),
        ETKFontChoice(title: "Party LET", regular: "PartyLetPlain", bold: "PartyLetPlain"),
        ETKFontChoice(title: "Snell Roundhand", regular: "SnellRoundhand", bold: "SnellRoundhand-Bold"),
        ETKFontChoice(title: "Zapfino", regular: "Zapfino", bold: "Zapfino"),
        ETKFontChoice(title: "Gill Sans", regular: "GillSans", bold: "GillSans-Bold"),
        ETKFontChoice(title: "Optima", regular: "Optima-Regular", bold: "Optima-Bold"),
        ETKFontChoice(title: "Palatino", regular: "Palatino-Roman", bold: "Palatino-Bold"),
        ETKFontChoice(title: "Times New Roman", regular: "TimesNewRomanPSMT", bold: "TimesNewRomanPS-BoldMT"),
        ETKFontChoice(title: "Trebuchet MS", regular: "TrebuchetMS", bold: "TrebuchetMS-Bold"),
        ETKFontChoice(title: "Verdana", regular: "Verdana", bold: "Verdana-Bold"),
        ETKFontChoice(title: "American Typewriter", regular: "AmericanTypewriter", bold: "AmericanTypewriter-Bold"),
        ETKFontChoice(title: "Arial Rounded MT Bold", regular: "ArialRoundedMTBold", bold: "ArialRoundedMTBold"),
    ]

    static let regions: [ETKRegion] = [
        ETKRegion(code: "US", name: "United States"),
        ETKRegion(code: "GB", name: "United Kingdom"),
        ETKRegion(code: "CA", name: "Canada"),
        ETKRegion(code: "AU", name: "Australia"),
        ETKRegion(code: "DE", name: "Germany"),
        ETKRegion(code: "FR", name: "France"),
        ETKRegion(code: "ES", name: "Spain"),
        ETKRegion(code: "IT", name: "Italy"),
        ETKRegion(code: "NL", name: "Netherlands"),
        ETKRegion(code: "SE", name: "Sweden"),
        ETKRegion(code: "PL", name: "Poland"),
        ETKRegion(code: "TR", name: "Turkey"),
        ETKRegion(code: "BR", name: "Brazil"),
        ETKRegion(code: "MX", name: "Mexico"),
        ETKRegion(code: "IN", name: "India"),
        ETKRegion(code: "ID", name: "Indonesia"),
        ETKRegion(code: "PH", name: "Philippines"),
        ETKRegion(code: "JP", name: "Japan"),
        ETKRegion(code: "KR", name: "South Korea"),
        ETKRegion(code: "TH", name: "Thailand"),
        ETKRegion(code: "VN", name: "Vietnam"),
        ETKRegion(code: "MY", name: "Malaysia"),
        ETKRegion(code: "SG", name: "Singapore"),
        ETKRegion(code: "SA", name: "Saudi Arabia"),
        ETKRegion(code: "AE", name: "United Arab Emirates"),
        ETKRegion(code: "RU", name: "Russia"),
        ETKRegion(code: "ZA", name: "South Africa"),
        ETKRegion(code: "NG", name: "Nigeria"),
        ETKRegion(code: "EG", name: "Egypt"),
    ]

    static let colors: [ETKColorPreset] = [
        ETKColorPreset(name: "Emerald", hex: "#52F2A6"),
        ETKColorPreset(name: "TikTok Pink", hex: "#FE2C55"),
        ETKColorPreset(name: "TikTok Cyan", hex: "#25F4EE"),
        ETKColorPreset(name: "Violet", hex: "#A78BFA"),
        ETKColorPreset(name: "Amber", hex: "#FFC857"),
        ETKColorPreset(name: "Ocean Blue", hex: "#4F8CFF"),
        ETKColorPreset(name: "Rose", hex: "#FF6B9A"),
        ETKColorPreset(name: "Mint", hex: "#7CF5D0"),
        ETKColorPreset(name: "Sunset", hex: "#FF8A4C"),
        ETKColorPreset(name: "Slate", hex: "#8FA3B8"),
        ETKColorPreset(name: "White", hex: "#FFFFFF"),
        ETKColorPreset(name: "Ink", hex: "#0B0F14"),
    ]

    static func font(named title: String) -> ETKFontChoice {
        fonts.first(where: { $0.title == title }) ?? fonts[0]
    }

    static func regionName(for code: String) -> String {
        guard let region = regions.first(where: { $0.code == code.uppercased() }) else { return code }
        return "\(region.name) (\(region.code))"
    }
}
