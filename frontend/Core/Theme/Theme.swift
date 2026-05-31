import SwiftUI

struct Theme {
    // MARK: - Colors
    struct Colors {
        // Core Teal Palette
        static let primary = Color(hex: "0D9488")       // Teal 600
        static let primaryLight = Color(hex: "14B8A6")   // Teal 500
        static let primaryDark = Color(hex: "0F766E")    // Teal 700
        static let primaryUltraLight = Color(hex: "CCFBF1") // Teal 100
        
        static let secondary = Color(hex: "06B6D4")      // Cyan 500
        static let accent = Color(hex: "10B981")          // Emerald 500 (Success)
        static let warning = Color(hex: "F59E0B")         // Amber 500
        static let danger = Color(hex: "EF4444")          // Rose Red
        
        // Neutral Colors — Light-first, with Dark fallback
        static func background(isDark: Bool) -> Color {
            isDark ? Color(hex: "0F172A") : Color.white
        }
        
        static func cardBackground(isDark: Bool) -> Color {
            isDark ? Color(hex: "1E293B") : Color.white
        }
        
        static func textPrimary(isDark: Bool) -> Color {
            isDark ? Color(hex: "F8FAFC") : Color(hex: "1F2937") // Gray 800
        }
        
        static func textSecondary(isDark: Bool) -> Color {
            isDark ? Color(hex: "94A3B8") : Color(hex: "6B7280")
        }
        
        static func textSecondaryClean(isDark: Bool) -> Color {
            isDark ? Color(hex: "94A3B8") : Color(hex: "6B7280")
        }
        
        static func border(isDark: Bool) -> Color {
            isDark ? Color(hex: "334155") : Color(hex: "E5E7EB") // Gray-200
        }
        
        // Skeleton shimmer
        static func skeletonBase(isDark: Bool) -> Color {
            isDark ? Color(hex: "1E293B") : Color(hex: "E5E7EB")
        }
        
        static func skeletonHighlight(isDark: Bool) -> Color {
            isDark ? Color(hex: "334155") : Color(hex: "F3F4F6")
        }
        
        // Soft tinted containers
        static func tintedSurface(isDark: Bool) -> Color {
            isDark ? Color(hex: "1E293B") : Color(hex: "F0FDFA") // Teal-50
        }
    }
    
    // MARK: - Card Gradients
    struct Gradients {
        static let tealGradient = LinearGradient(
            colors: [Color(hex: "0D9488"), Color(hex: "14B8A6")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        
        static let tealDeep = LinearGradient(
            colors: [Color(hex: "0F766E"), Color(hex: "0D9488"), Color(hex: "2DD4BF")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        
        static let obsidian = LinearGradient(
            colors: [Color(hex: "1E293B"), Color(hex: "334155")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        
        static let emeraldGreen = LinearGradient(
            colors: [Color(hex: "059669"), Color(hex: "10B981")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        
        static let luxuryGold = LinearGradient(
            colors: [Color(hex: "92400E"), Color(hex: "D97706"), Color(hex: "FBBF24")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        
        static let sunset = LinearGradient(
            colors: [Color(hex: "EC4899"), Color(hex: "F43F5E"), Color(hex: "F97316")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        
        // Soft pastel card background for light mode
        static let softTeal = LinearGradient(
            colors: [Color(hex: "CCFBF1"), Color(hex: "F0FDFA")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        
        // Platinum card
        static let platinum = LinearGradient(
            colors: [Color(hex: "374151"), Color(hex: "6B7280"), Color(hex: "9CA3AF")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        
        // Used for primary buttons
        static let indigoBlue = LinearGradient(
            colors: [Color(hex: "0D9488"), Color(hex: "14B8A6")],
            startPoint: .leading,
            endPoint: .trailing
        )
    }
    
    // MARK: - Typography
    struct Typography {
        static func font(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
            return .system(size: size, weight: weight, design: .rounded)
        }
        
        static func largeTitle(isDark: Bool) -> some ViewModifier {
            TypographyModifier(size: 32, weight: .bold, color: Colors.textPrimary(isDark: isDark))
        }
        
        static func title(isDark: Bool) -> some ViewModifier {
            TypographyModifier(size: 24, weight: .bold, color: Colors.textPrimary(isDark: isDark))
        }
        
        static func heading(isDark: Bool) -> some ViewModifier {
            TypographyModifier(size: 18, weight: .semibold, color: Colors.textPrimary(isDark: isDark))
        }
        
        static func body(isDark: Bool) -> some ViewModifier {
            TypographyModifier(size: 15, weight: .regular, color: Colors.textPrimary(isDark: isDark))
        }
        
        static func caption(isDark: Bool) -> some ViewModifier {
            TypographyModifier(size: 13, weight: .medium, color: Colors.textSecondaryClean(isDark: isDark))
        }
        
        static func money(size: CGFloat = 28, isDark: Bool) -> some ViewModifier {
            TypographyModifier(size: size, weight: .bold, color: Colors.textPrimary(isDark: isDark))
        }
    }
    
    // MARK: - Layout Constants
    struct Layout {
        static let cornerRadius: CGFloat = 20
        static let innerCornerRadius: CGFloat = 14
        static let padding: CGFloat = 20
        static let spacing: CGFloat = 14
        static let cardShadowRadius: CGFloat = 12
        static let cardShadowY: CGFloat = 6
    }
    
    // MARK: - Animations
    struct Animations {
        static let springTransition = Animation.spring(response: 0.4, dampingFraction: 0.8, blendDuration: 0)
        static let hoverScale: CGFloat = 1.02
        static let buttonPressScale: CGFloat = 0.96
    }
    
    // MARK: - Shadows
    struct Shadows {
        static func card(isDark: Bool) -> Color {
            isDark ? .black.opacity(0.3) : Color(hex: "0D9488").opacity(0.08)
        }
        
        static func elevated(isDark: Bool) -> Color {
            isDark ? .black.opacity(0.4) : .black.opacity(0.06)
        }
    }
}

// MARK: - Helpers & Extensions
struct TypographyModifier: ViewModifier {
    let size: CGFloat
    let weight: Font.Weight
    let color: Color
    
    func body(content: Content) -> some View {
        content
            .font(.system(size: size, weight: weight, design: .rounded))
            .foregroundColor(color)
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 1)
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
