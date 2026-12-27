import SwiftUI

extension Color {
    static let zenBackground = Color("ZenBackground", bundle: .main)
    static let zenAccent = Color("AccentColor", bundle: .main)

    // Bioluminescent Obsidian Glass tokens
    static let zenDarkBackground = Color(red: 0.025, green: 0.032, blue: 0.065)
    static let zenCardBackground = Color(red: 0.075, green: 0.095, blue: 0.165, opacity: 0.78)
    static let zenSurfaceElevated = Color(red: 0.10, green: 0.13, blue: 0.22, opacity: 0.84)
    static let zenGlow = Color(red: 0.22, green: 0.88, blue: 1.00)
    static let zenAuroraViolet = Color(red: 0.56, green: 0.36, blue: 1.00)
    static let zenAuroraTeal = Color(red: 0.16, green: 0.94, blue: 0.76)
    static let zenGoldAccent = Color(red: 1.00, green: 0.80, blue: 0.42)
    static let zenTextSecondary = Color(red: 0.74, green: 0.80, blue: 0.92, opacity: 0.78)
}

extension LinearGradient {
    static var zenPrimary: LinearGradient {
        LinearGradient(
            colors: [.zenGlow, .zenAuroraViolet],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var zenBioluminescent: LinearGradient {
        LinearGradient(
            colors: [.zenGlow, .zenAuroraTeal],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static func zenGlassBorder(accent: Color = .zenGlow) -> LinearGradient {
        LinearGradient(
            colors: [
                Color.white.opacity(0.28),
                accent.opacity(0.32),
                Color.white.opacity(0.04),
                Color.zenAuroraViolet.opacity(0.18)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

extension HapticTexture {
    var accentPrimary: Color {
        switch id {
        case "bubble_wrap":
            return Color(red: 0.22, green: 0.88, blue: 1.00)
        case "kinetic_sand":
            return Color(red: 1.00, green: 0.72, blue: 0.28)
        case "typewriter":
            return Color(red: 0.62, green: 0.42, blue: 1.00)
        case "gears":
            return Color(red: 0.36, green: 0.54, blue: 1.00)
        case "heavy_rain":
            return Color(red: 0.18, green: 0.58, blue: 1.00)
        case "stepping_snow":
            return Color(red: 0.66, green: 0.92, blue: 1.00)
        case "ocean_waves":
            return Color(red: 0.10, green: 0.72, blue: 0.92)
        case "campfire":
            return Color(red: 1.00, green: 0.56, blue: 0.22)
        default:
            return .zenGlow
        }
    }

    var accentSecondary: Color {
        switch id {
        case "bubble_wrap":
            return Color(red: 0.16, green: 0.94, blue: 0.76)
        case "kinetic_sand":
            return Color(red: 1.00, green: 0.48, blue: 0.36)
        case "typewriter":
            return Color(red: 1.00, green: 0.36, blue: 0.68)
        case "gears":
            return Color(red: 0.44, green: 0.90, blue: 1.00)
        case "heavy_rain":
            return Color(red: 0.15, green: 0.90, blue: 0.78)
        case "stepping_snow":
            return Color(red: 0.55, green: 0.62, blue: 1.00)
        case "ocean_waves":
            return Color(red: 0.24, green: 0.46, blue: 1.00)
        case "campfire":
            return Color(red: 1.00, green: 0.30, blue: 0.26)
        default:
            return .zenAuroraViolet
        }
    }

    var accentGradient: LinearGradient {
        LinearGradient(
            colors: [accentPrimary, accentSecondary],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

extension TexturePack {
    var accentPrimary: Color {
        switch id {
        case "free_pack":
            return Color(red: 0.22, green: 0.88, blue: 1.00)
        case "mechanical_pack":
            return Color(red: 0.62, green: 0.42, blue: 1.00)
        case "nature_pack":
            return Color(red: 0.15, green: 0.90, blue: 0.78)
        case "elements_pack":
            return Color(red: 1.00, green: 0.56, blue: 0.22)
        default:
            return .zenGlow
        }
    }

    var accentSecondary: Color {
        switch id {
        case "free_pack":
            return Color(red: 0.16, green: 0.94, blue: 0.76)
        case "mechanical_pack":
            return Color(red: 1.00, green: 0.36, blue: 0.68)
        case "nature_pack":
            return Color(red: 0.18, green: 0.58, blue: 1.00)
        case "elements_pack":
            return Color(red: 0.10, green: 0.72, blue: 0.92)
        default:
            return .zenAuroraViolet
        }
    }

    var accentGradient: LinearGradient {
        LinearGradient(
            colors: [accentPrimary, accentSecondary],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

struct ZenBackgroundModifier: ViewModifier {
    func body(content: Content) -> some View {
        ZStack {
            Color.zenDarkBackground
                .ignoresSafeArea()
            content
        }
    }
}

extension View {
    func zenBackgroundStyle() -> some View {
        self.modifier(ZenBackgroundModifier())
    }
}
