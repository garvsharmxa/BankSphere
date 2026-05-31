import SwiftUI

struct RegisterView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.colorScheme) var systemScheme
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            Theme.Colors.background(isDark: isDark)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Text("Create Account")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
                        
                        Text("Join BankSphere to manage your wealth instantly")
                            .font(.system(size: 14, design: .rounded))
                            .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 20)
                    
                    // Form fields
                    VStack(spacing: 16) {
                        HStack(spacing: 16) {
                            CustomTextField(
                                title: "FIRST NAME",
                                placeholder: "John",
                                text: $authViewModel.firstName,
                                iconName: "person.fill",
                                isDark: isDark
                            )
                            
                            CustomTextField(
                                title: "LAST NAME",
                                placeholder: "Doe",
                                text: $authViewModel.lastName,
                                iconName: "person.fill",
                                isDark: isDark
                            )
                        }
                        
                        CustomTextField(
                            title: "EMAIL ADDRESS",
                            placeholder: "john.doe@example.com",
                            text: $authViewModel.email,
                            iconName: "envelope.fill",
                            keyboardType: .emailAddress,
                            isDark: isDark
                        )
                        
                        CustomTextField(
                            title: "PASSWORD",
                            placeholder: "Create security password",
                            text: $authViewModel.password,
                            iconName: "lock.fill",
                            isSecure: true,
                            isDark: isDark
                        )
                        
                        CustomTextField(
                            title: "PHONE NUMBER",
                            placeholder: "+1 (234) 567-890",
                            text: $authViewModel.phoneNumber,
                            iconName: "phone.fill",
                            keyboardType: .phonePad,
                            isDark: isDark
                        )
                        
                        CustomTextField(
                            title: "RESIDENTIAL ADDRESS",
                            placeholder: "123 Main St, New York",
                            text: $authViewModel.address,
                            iconName: "mappin.and.ellipse",
                            isDark: isDark
                        )
                    }
                    .padding()
                    .background(Theme.Colors.cardBackground(isDark: isDark))
                    .cornerRadius(Theme.Layout.cornerRadius)
                    .shadow(color: .black.opacity(isDark ? 0.3 : 0.05), radius: 10, x: 0, y: 5)
                    
                    // Error message
                    if let error = authViewModel.errorMessage {
                        Text(error)
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(Theme.Colors.danger)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    
                    // Register Action Button
                    CustomButton(
                        title: "Sign Up & Get Started",
                        isLoading: authViewModel.isLoading,
                        style: .filled,
                        isDark: isDark
                    ) {
                        Task {
                            await authViewModel.register()
                        }
                    }
                    
                    Button(action: {
                        dismiss()
                    }) {
                        Text("Already have an account? Sign In")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundColor(Theme.Colors.primary)
                    }
                    .padding(.bottom, 20)
                }
                .padding(.horizontal, Theme.Layout.padding)
            }
        }
        .navigationBarBackButtonHidden(authViewModel.isLoading)
    }
    
    private var isDark: Bool {
        systemScheme == .dark
    }
}
