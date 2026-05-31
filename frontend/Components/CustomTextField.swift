import SwiftUI

struct CustomTextField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    let iconName: String
    var isSecure: Bool = false
    var keyboardType: UIKeyboardType = .default
    let isDark: Bool
    
    @State private var isSecuredVisible: Bool = false
    @FocusState private var isFocused: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
            
            HStack(spacing: 12) {
                Image(systemName: iconName)
                    .foregroundColor(isFocused ? Theme.Colors.primary : Theme.Colors.textSecondary(isDark: isDark))
                    .frame(width: 20)
                
                if isSecure && !isSecuredVisible {
                    SecureField(placeholder, text: $text)
                        .focused($isFocused)
                        .font(.system(size: 15, design: .rounded))
                        .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
                        .keyboardType(keyboardType)
                } else {
                    TextField(placeholder, text: $text)
                        .focused($isFocused)
                        .font(.system(size: 15, design: .rounded))
                        .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
                        .keyboardType(keyboardType)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                }
                
                if isSecure {
                    Button(action: {
                        isSecuredVisible.toggle()
                    }) {
                        Image(systemName: isSecuredVisible ? "eye.slash" : "eye")
                            .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
                    }
                }
            }
            .padding()
            .background(Theme.Colors.cardBackground(isDark: isDark))
            .cornerRadius(Theme.Layout.innerCornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Layout.innerCornerRadius)
                    .stroke(isFocused ? Theme.Colors.primary : Theme.Colors.border(isDark: isDark), lineWidth: 1.5)
            )
            .animation(.easeInOut(duration: 0.2), value: isFocused)
        }
    }
}
