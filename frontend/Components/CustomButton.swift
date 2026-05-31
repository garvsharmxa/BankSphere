import SwiftUI

struct CustomButton: View {
    let title: String
    var isLoading: Bool = false
    var style: ButtonStyleType = .filled
    let isDark: Bool
    let action: () -> Void
    
    enum ButtonStyleType {
        case filled
        case outlined
        case danger
    }
    
    var body: some View {
        Button(action: {
            guard !isLoading else { return }
            let impact = UIImpactFeedbackGenerator(style: .medium)
            impact.impactOccurred()
            action()
        }) {
            HStack(spacing: 8) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: style == .outlined ? Theme.Colors.primary : .white))
                } else {
                    Text(title)
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(backgroundView)
            .foregroundColor(foregroundColor)
            .cornerRadius(Theme.Layout.cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Layout.cornerRadius)
                    .stroke(borderColor, lineWidth: style == .outlined ? 2 : 0)
            )
            .scaleEffect(isLoading ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: isLoading)
        }
        .disabled(isLoading)
        .buttonStyle(AnimatedButtonStyle())
    }
    
    @ViewBuilder
    private var backgroundView: some View {
        switch style {
        case .filled:
            Theme.Gradients.tealGradient
        case .outlined:
            Color.clear
        case .danger:
            LinearGradient(colors: [Color(hex: "EF4444"), Color(hex: "F87171")], startPoint: .leading, endPoint: .trailing)
        }
    }
    
    private var foregroundColor: Color {
        switch style {
        case .filled, .danger:
            return .white
        case .outlined:
            return Theme.Colors.primary
        }
    }
    
    private var borderColor: Color {
        switch style {
        case .outlined:
            return Theme.Colors.primary
        default:
            return .clear
        }
    }
}

struct AnimatedButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? Theme.Animations.buttonPressScale : 1.0)
            .opacity(configuration.isPressed ? 0.9 : 1.0)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}
