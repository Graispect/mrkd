//  Theme.swift
//  mrkd

import SwiftUI

struct MrkdTheme {

    static let bg = Color(red: 0.18, green: 0.18, blue: 0.18)           // #2E2E2E

    static let cardDark = Color(red: 0.22, green: 0.22, blue: 0.22)     // #383838
    static let buttonBG = Color(red: 0.22, green: 0.22, blue: 0.22)     // #383838
    static let hairline = Color.white.opacity(0.12)
    static let hairlineStrong = Color.white.opacity(0.18)

    static let textMain = Color(red: 0.80, green: 0.80, blue: 0.80)     // #CCCCCC
    static let textSub = Color(red: 0.80, green: 0.80, blue: 0.80)      // #CCCCCC
    static let gray = Color(red: 0.80, green: 0.80, blue: 0.80)         // #CCCCCC
    static let lightGray = Color(red: 0.80, green: 0.80, blue: 0.80)    // #CCCCCC

    // core palette
    static let neonGreen = Color(red: 0.0, green: 1.0, blue: 0.2)
    static let neonBlue = Color(red: 0.0, green: 0.6, blue: 1.0)
    static let blue = Color(red: 0.0, green: 0.0, blue: 1.0)           // #0000FF
    static let bieberPurple = Color(red: 0.58, green: 0.29, blue: 0.92)
    static let neonPurple = Color(red: 0.7, green: 0.2, blue: 1.0)
    static let neonPink = Color(red: 1.0, green: 0.2, blue: 0.6)
    static let babyBlue = Color(red: 0.53, green: 0.81, blue: 0.98)
    static let navy = Color(red: 0.0, green: 0.0, blue: 0.5)

    // mark type colors (for pins, icons, general use)
    static let beenColor = babyBlue
    static let willColor = blue
    static let wantColor = babyBlue
    static let gotColor = neonGreen

    // tab-specific text colors
    static let beenText = neonPink
    static let beenEdge = babyBlue
    static let willText = neonBlue
    static let willEdge = blue
    static let wantText = babyBlue
    static let wantEdge = navy
    static let gotText = bieberPurple
    static let gotEdge = neonGreen

    static let radiusControl: CGFloat = 10
    static let radiusCard: CGFloat = 24

    static func vt(_ size: CGFloat) -> Font {
        .custom("VT323-Regular", size: size, relativeTo: .body)
    }

    static func textColor(for type: MarkType) -> Color {
        switch type {
        case .been: beenText
        case .will: willText
        case .want: wantText
        case .got:  gotText
        }
    }

    static func edgeColor(for type: MarkType) -> Color {
        switch type {
        case .been: beenEdge
        case .will: willEdge
        case .want: wantEdge
        case .got:  gotEdge
        }
    }
}
