import SwiftUI
import SwiftData

@main
struct BankSphereApp: App {
    @StateObject private var authViewModel = AuthViewModel()
    @AppStorage("isDarkModeEnabled") private var isDarkModeEnabled = false
    
    var body: some Scene {
        WindowGroup {
            Group {
                if authViewModel.isAuthenticated {
                    MainTabBarContainerView()
                        .environmentObject(authViewModel)
                } else {
                    LoginView()
                        .environmentObject(authViewModel)
                }
            }
            .preferredColorScheme(isDarkModeEnabled ? .dark : .light)
            .animation(.default, value: authViewModel.isAuthenticated)
            .onReceive(NotificationCenter.default.publisher(for: .sessionExpiredNotification)) { _ in
                // Perform automated security lockout
                authViewModel.isAuthenticated = false
            }
        }
    }
}
