import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.colorScheme) var systemScheme
    
    @State private var logoScale: CGFloat = 0.6
    @State private var logoOpacity: Double = 0
    @State private var formOffset: CGFloat = 30
    @State private var formOpacity: Double = 0
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Pure white base
                Color.white.ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        // MARK: - Teal Hero Header
                        ZStack {
                            // Teal gradient hero
                            LinearGradient(
                                colors: [
                                    Color(hex: "0F766E"),
                                    Color(hex: "0D9488"),
                                    Color(hex: "14B8A6")
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            
                            // Decorative shapes
                            Circle()
                                .fill(.white.opacity(0.06))
                                .frame(width: 200, height: 200)
                                .offset(x: 100, y: -40)
                            
                            Circle()
                                .fill(.white.opacity(0.04))
                                .frame(width: 150, height: 150)
                                .offset(x: -120, y: 60)
                            
                            Circle()
                                .fill(.white.opacity(0.08))
                                .frame(width: 80, height: 80)
                                .offset(x: 140, y: 80)
                            
                            // Logo + Title
                            VStack(spacing: 12) {
                                ZStack {
                                    // Outer glow ring
                                    Circle()
                                        .fill(.white.opacity(0.1))
                                        .frame(width: 110, height: 110)
                                    
                                    // Inner circle
                                    Circle()
                                        .fill(.white.opacity(0.2))
                                        .frame(width: 80, height: 80)
                                    
                                    Image(systemName: "building.columns.fill")
                                        .font(.system(size: 36, weight: .medium))
                                        .foregroundColor(.white)
                                }
                                .scaleEffect(logoScale)
                                .opacity(logoOpacity)
                                
                                Text("BankSphere")
                                    .font(.system(size: 32, weight: .black, design: .rounded))
                                    .foregroundColor(.white)
                                
                                Text("Secure · Smart · Simple")
                                    .font(.system(size: 14, weight: .medium, design: .rounded))
                                    .foregroundColor(.white.opacity(0.8))
                                    .tracking(1)
                            }
                            .padding(.top, 20)
                        }
                        .frame(height: 300)
                        .clipShape(
                            RoundedCornerShape(radius: 32, corners: [.bottomLeft, .bottomRight])
                        )
                        .shadow(color: Color(hex: "0D9488").opacity(0.3), radius: 20, x: 0, y: 10)
                        
                        // MARK: - Login Form
                        VStack(spacing: 24) {
                            // Welcome text
                            VStack(spacing: 6) {
                                Text("Welcome Back")
                                    .font(.system(size: 24, weight: .bold, design: .rounded))
                                    .foregroundColor(Color(hex: "1F2937"))
                                
                                Text("Sign in to continue to your account")
                                    .font(.system(size: 14, weight: .regular, design: .rounded))
                                    .foregroundColor(Color(hex: "9CA3AF"))
                            }
                            .padding(.top, 32)
                            
                            // Input fields
                            VStack(spacing: 16) {
                                // Email field
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Email Address")
                                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                                        .foregroundColor(Color(hex: "374151"))
                                    
                                    HStack(spacing: 12) {
                                        Image(systemName: "envelope.fill")
                                            .foregroundColor(Theme.Colors.primary)
                                            .frame(width: 20)

                                        ZStack(alignment: .leading) {
                                            if authViewModel.email.isEmpty {
                                                Text("john.doe@example.com")
                                                    .foregroundColor(Color(hex: "5f6b7a"))
                                                    .font(.system(size: 15, design: .rounded))
                                            }

                                            TextField("", text: $authViewModel.email)
                                                .font(.system(size: 15, design: .rounded))
                                                .foregroundColor(Color(hex: "1F2937"))
                                                .keyboardType(.emailAddress)
                                                .autocapitalization(.none)
                                                .disableAutocorrection(true)
                                        }
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 14)
                                    .background(Color(hex: "F9FAFB"))
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color(hex: "E5E7EB"), lineWidth: 1)
                                    )
                                }
                                
                                // Password field
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Password")
                                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                                        .foregroundColor(Color(hex: "374151"))
                                    
                                    HStack(spacing: 12) {
                                        Image(systemName: "lock.fill")
                                            .foregroundColor(Theme.Colors.primary)
                                            .frame(width: 20)
                                        
                                        SecureField("Enter your password", text: $authViewModel.password)
                                            .font(.system(size: 15, design: .rounded))
                                            .foregroundColor(Color(hex: "1F2937"))
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 14)
                                    .background(Color(hex: "F9FAFB"))
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color(hex: "E5E7EB"), lineWidth: 1)
                                    )
                                }
                            }
                            
                            // Error message
                            if let error = authViewModel.errorMessage {
                                HStack(spacing: 8) {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .font(.system(size: 13))
                                    Text(error)
                                        .font(.system(size: 13, weight: .medium, design: .rounded))
                                }
                                .foregroundColor(Theme.Colors.danger)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Theme.Colors.danger.opacity(0.08))
                                .cornerRadius(10)
                            }
                            
                            // Sign In Button + Biometrics
                            HStack(spacing: 12) {
                                Button(action: {
                                    guard !authViewModel.isLoading else { return }
                                    let impact = UIImpactFeedbackGenerator(style: .medium)
                                    impact.impactOccurred()
                                    Task { await authViewModel.login() }
                                }) {
                                    HStack(spacing: 8) {
                                        if authViewModel.isLoading {
                                            ProgressView()
                                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                        } else {
                                            Text("Sign In")
                                                .font(.system(size: 16, weight: .bold, design: .rounded))
                                            Image(systemName: "arrow.right")
                                                .font(.system(size: 14, weight: .bold))
                                        }
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .foregroundColor(.white)
                                    .background(
                                        LinearGradient(
                                            colors: [Color(hex: "0D9488"), Color(hex: "14B8A6")],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .cornerRadius(14)
                                    .shadow(color: Color(hex: "0D9488").opacity(0.35), radius: 12, x: 0, y: 6)
                                }
                                .disabled(authViewModel.isLoading)
                                .buttonStyle(AnimatedButtonStyle())
                                
                                if authViewModel.isBiometricsAvailable {
                                    Button(action: {
                                        Task { await authViewModel.loginWithBiometrics() }
                                    }) {
                                        Image(systemName: biometricIconName)
                                            .font(.system(size: 22, weight: .medium))
                                            .foregroundColor(.white)
                                            .frame(width: 56, height: 54)
                                            .background(
                                                LinearGradient(
                                                    colors: [Color(hex: "0F766E"), Color(hex: "0D9488")],
                                                    startPoint: .top,
                                                    endPoint: .bottom
                                                )
                                            )
                                            .cornerRadius(14)
                                            .shadow(color: Color(hex: "0D9488").opacity(0.3), radius: 8, x: 0, y: 4)
                                    }
                                    .buttonStyle(AnimatedButtonStyle())
                                }
                            }
                            
                            // Divider
                            HStack {
                                Rectangle()
                                    .fill(Color(hex: "E5E7EB"))
                                    .frame(height: 1)
                                Text("or")
                                    .font(.system(size: 12, weight: .medium, design: .rounded))
                                    .foregroundColor(Color(hex: "9CA3AF"))
                                    .padding(.horizontal, 12)
                                Rectangle()
                                    .fill(Color(hex: "E5E7EB"))
                                    .frame(height: 1)
                            }
                            
                            // Sign Up Link
                            NavigationLink(destination: RegisterView().environmentObject(authViewModel)) {
                                HStack(spacing: 6) {
                                    Text("Don't have an account?")
                                        .font(.system(size: 14, design: .rounded))
                                        .foregroundColor(Color(hex: "6B7280"))
                                    
                                    Text("Create One")
                                        .font(.system(size: 14, weight: .bold, design: .rounded))
                                        .foregroundColor(Theme.Colors.primary)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color(hex: "F0FDFA"))
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color(hex: "CCFBF1"), lineWidth: 1.5)
                                )
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.bottom, 40)
                    }
                }
            }
            .onAppear {
                withAnimation(.spring(response: 0.8, dampingFraction: 0.7).delay(0.1)) {
                    logoScale = 1.0
                    logoOpacity = 1.0
                }
                withAnimation(.easeOut(duration: 0.5).delay(0.3)) {
                    formOffset = 0
                    formOpacity = 1.0
                }
            }
        }
    }
    
    private var isDark: Bool { systemScheme == .dark }
    
    private var biometricIconName: String {
        switch BiometricAuthManager.shared.biometricType {
        case .faceID: return "faceid"
        case .touchID: return "touchid"
        default: return "lock.shield.fill"
        }
    }
}

// MARK: - Custom rounded corner shape for hero section
struct RoundedCornerShape: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners
    
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}
