import SwiftUI

struct MainTabBarContainerView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @AppStorage("isDarkModeEnabled") private var isDarkModeEnabled = false
    
    var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "house.fill")
                }
            
            TransferView()
                .tabItem {
                    Label("Transfer", systemImage: "paperplane.fill")
                }
            
            CardsListView()
                .tabItem {
                    Label("Cards", systemImage: "creditcard.fill")
                }
            
            KycVerificationView()
                .tabItem {
                    Label("KYC", systemImage: "checkmark.shield.fill")
                }
            
            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.crop.circle.fill")
                }
        }
        .tint(Theme.Colors.primary)
        .preferredColorScheme(isDarkModeEnabled ? .dark : .light)
    }
}

struct MainTabBarContainerView_Previews: PreviewProvider {
    static var previews: some View {
        MainTabBarContainerView()
            .environmentObject(AuthViewModel())
    }
}
