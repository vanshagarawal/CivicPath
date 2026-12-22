//
//  Theme.swift
//  CIVIC PATH NEW
//
//  Created by student on 18/10/26.
//


import SwiftUI

extension Color {
    /// Color(hex: 0x800020)
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}

// Colours taken from the Stitch design
enum Theme {
    static let primary = Color(hex: 0x570013)
    static let primaryContainer = Color(hex: 0x800020)
    static let secondaryContainer = Color(hex: 0xFF8199)
    static let background = Color(hex: 0xFFF8F6)
    static let surfaceLow = Color(hex: 0xFFF0F1)
    static let surfaceHigh = Color(hex: 0xFFE1E5)
    static let outline = Color(hex: 0x8C7071)
    static let outlineVariant = Color(hex: 0xE0BFBF)
    static let onSurface = Color(hex: 0x28171A)
    static let onSurfaceVariant = Color(hex: 0x584141)
    static let gold = Color(hex: 0xC9A227)
    static let goldText = Color(hex: 0x8A6B0A)
    static let goldFill = Color(hex: 0xFFF9E6)

    // Added for the form screen
    static let ink = Color(hex: 0x2B1A1D)
    static let deep = Color(hex: 0x5C0A1E)
    static let muted = Color(hex: 0x7A5B61)
    static let blush = Color(hex: 0xF8E8EC)
    static let toggleOff = Color(hex: 0xE5D5DA)
    static let rose = Color(hex: 0xB5475F)
}

// White rounded card with a burgundy border and soft shadow
struct ThemeCardStyle: ViewModifier {
    var border: Double = 0.2
    var shadow: Double = 0.06

    func body(content: Content) -> some View {
        content
            .background(Color.white, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(Theme.primaryContainer.opacity(border), lineWidth: 1)
            )
            .shadow(color: Theme.primaryContainer.opacity(shadow), radius: 12, x: 0, y: 8)
    }
}

extension View {
    func themeCard(border: Double = 0.2, shadow: Double = 0.06) -> some View {
        modifier(ThemeCardStyle(border: border, shadow: shadow))
    }
}
