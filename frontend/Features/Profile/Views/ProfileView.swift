import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.colorScheme) var systemScheme
    
    @AppStorage("isDarkModeEnabled") private var isDarkModeEnabled = false
    @AppStorage("isBiometricsEnabled") private var isBiometricsEnabled = false
    
    @State private var showChangePasswordSheet = false
    @State private var currentPassword = ""
    @State private var newPassword = ""
    @State private var isSubmitting = false
    @State private var errorMessage: String? = nil
    @State private var successMessage: String? = nil
    
    var body: some View {
        ZStack {
            Theme.Colors.background(isDark: isDark)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    profileHeader
                    
                    settingsSection
                    
                    securityActionsSection
                    
                    logoutSection
                    
                    Spacer()
                }
                .padding(.horizontal, Theme.Layout.padding)
            }
        }
        .navigationTitle("Profile Settings")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showChangePasswordSheet) {
            changePasswordSheet
        }
    }
    
    private var isDark: Bool {
        isDarkModeEnabled
    }
    
    // MARK: - Subviews
    private var profileHeader: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(Theme.Gradients.tealGradient)
                        .frame(width: 60, height: 60)
                    
                    Text(avatarInitials)
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(fullName)
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
                    
                    Text(authViewModel.email)
                        .font(.system(size: 13, design: .rounded))
                        .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
                }
            }
            .padding(.top, 10)
        }
    }
    
    private var settingsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("PREFERENCES")
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
            
            VStack(spacing: 16) {
                // Appearance toggle
                HStack {
                    Label {
                        Text("Dark Mode Theme")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
                    } icon: {
                        Image(systemName: "moon.stars.fill")
                            .foregroundColor(Theme.Colors.primary)
                    }
                    
                    Spacer()
                    
                    Toggle("", isOn: $isDarkModeEnabled)
                        .toggleStyle(SwitchToggleStyle(tint: Theme.Colors.accent))
                }
                
                // Biometrics toggle (Face ID)
                if authViewModel.isBiometricsAvailable {
                    HStack {
                        Label {
                            Text("Face ID Authentication")
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
                        } icon: {
                            Image(systemName: "faceid")
                                .foregroundColor(Theme.Colors.secondary)
                        }
                        
                        Spacer()
                        
                        Toggle("", isOn: $isBiometricsEnabled)
                            .toggleStyle(SwitchToggleStyle(tint: Theme.Colors.accent))
                    }
                }
            }
            .padding()
            .background(Theme.Colors.cardBackground(isDark: isDark))
            .cornerRadius(Theme.Layout.cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Layout.cornerRadius)
                    .stroke(Theme.Colors.border(isDark: isDark), lineWidth: 1)
            )
        }
    }
    
    private var securityActionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("SECURITY")
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
            
            Button(action: { showChangePasswordSheet = true }) {
                HStack {
                    Label {
                        Text("Change Security Password")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
                    } icon: {
                        Image(systemName: "lock.shield.fill")
                            .foregroundColor(Theme.Colors.warning)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
                }
                .padding()
                .background(Theme.Colors.cardBackground(isDark: isDark))
                .cornerRadius(Theme.Layout.cornerRadius)
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.Layout.cornerRadius)
                        .stroke(Theme.Colors.border(isDark: isDark), lineWidth: 1)
                )
            }
        }
    }
    
    private var logoutSection: some View {
        CustomButton(
            title: "Log Out",
            style: .danger,
            isDark: isDark
        ) {
            authViewModel.logout()
        }
    }
    
    // MARK: - Change Password Sheet
    private var changePasswordSheet: some View {
        ZStack {
            Theme.Colors.background(isDark: isDark)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Text("Change Password")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
                    .padding(.top, 20)
                
                VStack(spacing: 16) {
                    CustomTextField(
                        title: "CURRENT PASSWORD",
                        placeholder: "Enter current password",
                        text: $currentPassword,
                        iconName: "lock.fill",
                        isSecure: true,
                        isDark: isDark
                    )
                    
                    CustomTextField(
                        title: "NEW PASSWORD",
                        placeholder: "Create new password",
                        text: $newPassword,
                        iconName: "lock.shield.fill",
                        isSecure: true,
                        isDark: isDark
                    )
                }
                .padding()
                .background(Theme.Colors.cardBackground(isDark: isDark))
                .cornerRadius(12)
                
                if let error = errorMessage {
                    Text(error)
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(Theme.Colors.danger)
                }
                
                if let success = successMessage {
                    Text(success)
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(Theme.Colors.accent)
                }
                
                CustomButton(
                    title: "Update Password",
                    isLoading: isSubmitting,
                    style: .filled,
                    isDark: isDark
                ) {
                    Task {
                        await changePassword()
                    }
                }
                
                Spacer()
            }
            .padding(.horizontal, Theme.Layout.padding)
        }
    }
    
    // MARK: - Helper getters
    private var fullName: String {
        let f = authViewModel.firstName
        let l = authViewModel.lastName
        return f.isEmpty ? "BankSphere Customer" : "\(f) \(l)"
    }
    
    private var avatarInitials: String {
        let f = authViewModel.firstName.prefix(1)
        let l = authViewModel.lastName.prefix(1)
        return f.isEmpty ? "BS" : "\(f)\(l)".uppercased()
    }
    
    // MARK: - Logic
    private func changePassword() async {
        guard !currentPassword.isEmpty && !newPassword.isEmpty else { return }
        
        isSubmitting = true
        errorMessage = nil
        successMessage = nil
        
        do {
            let body = [
                "currentPassword": currentPassword,
                "newPassword": newPassword
            ]
            
            // Call change-password endpoint on AuthController (AuthService via Gateway Route 6)
            let wrapper: GatewayResponse<ObjectDTO> = try await NetworkManager.shared.request(
                urlPath: APIEndpoints.changePassword,
                method: "POST",
                body: body,
                useAuth: true
            )
            
            if wrapper.success {
                successMessage = "Password updated successfully!"
                currentPassword = ""
                newPassword = ""
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    showChangePasswordSheet = false
                    successMessage = nil
                }
            } else {
                throw NetworkError.httpError(statusCode: 400, message: wrapper.message ?? "Failed to change password")
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        isSubmitting = false
    }
}
struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        ProfileView()
            .environmentObject(AuthViewModel())
    }
}
