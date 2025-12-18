//
//  AppTheme.swift
//  InteractiveAvatarDemo
//
//  Created by Farrukh on 18/12/2025.
//

import Foundation
import SwiftUI

struct AppTheme {

    // MARK: - Core Colors
    struct Colors {

        // Backgrounds
        static let backgroundPrimary   = Color(hex: "#0B0F14") // Near black
        static let backgroundSecondary = Color(hex: "#111827") // Dark slate
        static let surface             = Color(hex: "#1F2933") // Cards / sheets

        // Text
        static let textPrimary   = Color(hex: "#E5E7EB") // Almost white
        static let textSecondary = Color(hex: "#9CA3AF") // Muted gray
        static let textDisabled  = Color(hex: "#6B7280")

        // Accent / Brand
        static let accentPrimary   = Color(hex: "#3B82F6") // Blue
        static let accentSecondary = Color(hex: "#6366F1") // Indigo
        static let accentSuccess   = Color(hex: "#22C55E")
        static let accentWarning   = Color(hex: "#F59E0B")
        static let accentError     = Color(hex: "#EF4444")

        // Borders / Dividers
        static let divider = Color(hex: "#374151")

        // Overlays
        static let overlay = Color.black.opacity(0.6)
        static let shadow = Color.black
    }

    // MARK: - Gradients
    struct Gradients {

        static let primary = LinearGradient(
            colors: [
                Colors.accentPrimary,
                Colors.accentSecondary
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        static let darkSurface = LinearGradient(
            colors: [
                Colors.backgroundSecondary,
                Colors.surface
            ],
            startPoint: .top,
            endPoint: .bottom
        )

        static let premiumGlow = LinearGradient(
            colors: [
                Color(hex: "#1E3A8A"), // Deep blue
                Color(hex: "#312E81"), // Indigo dark
                Color(hex: "#020617")  // Almost black
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}


extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)

        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
