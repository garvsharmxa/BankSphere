import SwiftUI

struct CreateAccountView: View {
    @EnvironmentObject var dashboardViewModel: DashboardViewModel
    @Environment(\.colorScheme) var systemScheme
    @Environment(\.dismiss) var dismiss
    
    @State private var accountType = "SAVINGS"
    @State private var initialBalance = "500.0"
    @State private var currency = "USD"
    @State private var isLoading = false
    @State private var errorMessage: String? = nil
    
    let accountTypes = ["SAVINGS", "CURRENT"]
    let currencies = ["USD", "EUR", "GBP"]
    
    var body: some View {
        ZStack {
            Theme.Colors.background(isDark: isDark)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 8) {
                    Text("New Bank Account")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
                    Text("Open a new digital account in seconds")
                        .font(.system(size: 14, design: .rounded))
                        .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
                }
                .padding(.top, 20)
                
                // Form Card
                VStack(spacing: 20) {
                    // Account Type Picker
                    VStack(alignment: .leading, spacing: 8) {
                        Text("ACCOUNT TYPE")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
                        
                        Picker("Account Type", selection: $accountType) {
                            ForEach(accountTypes, id: \.self) { type in
                                Text(type).tag(type)
                            }
                        }
                        .pickerStyle(SegmentedPickerStyle())
                    }
                    
                    // Currency Picker
                    VStack(alignment: .leading, spacing: 8) {
                        Text("ACCOUNT CURRENCY")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
                        
                        Picker("Currency", selection: $currency) {
                            ForEach(currencies, id: \.self) { curr in
                                Text(curr).tag(curr)
                            }
                        }
                        .pickerStyle(SegmentedPickerStyle())
                    }
                    
                    // Initial Deposit
                    CustomTextField(
                        title: "INITIAL FUNDING AMOUNT ($)",
                        placeholder: "e.g. 500.00",
                        text: $initialBalance,
                        iconName: "dollarsign.circle.fill",
                        keyboardType: .decimalPad,
                        isDark: isDark
                    )
                }
                .padding(20)
                .background(Theme.Colors.cardBackground(isDark: isDark))
                .cornerRadius(Theme.Layout.cornerRadius)
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.Layout.cornerRadius)
                        .stroke(Theme.Colors.border(isDark: isDark), lineWidth: 1)
                )
                
                if let error = errorMessage {
                    Text(error)
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(Theme.Colors.danger)
                        .multilineTextAlignment(.center)
                }
                
                Spacer()
                
                CustomButton(
                    title: "Open Account",
                    isLoading: isLoading,
                    style: .filled,
                    isDark: isDark
                ) {
                    Task {
                        await createAccount()
                    }
                }
            }
            .padding(.horizontal, Theme.Layout.padding)
        }
        .navigationTitle("Add Account")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var isDark: Bool {
        systemScheme == .dark
    }
    
    private func createAccount() async {
        guard let customerId = KeychainManager.shared.customerId else { return }
        guard let bal = Double(initialBalance), bal >= 0 else {
            errorMessage = "Please enter a valid starting balance"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let body: [String: Any] = [
                "customerId": customerId,
                "accountType": accountType,
                "balance": bal,
                "currency": currency
            ]
            
            let wrapper: GatewayResponse<AccountDTO> = try await NetworkManager.shared.request(
                urlPath: APIEndpoints.accounts,
                method: "POST",
                body: body,
                useAuth: true
            )
            
            if wrapper.success {
                // Refresh dashboard accounts list
                await dashboardViewModel.fetchDashboardData()
                isLoading = false
                dismiss()
            } else {
                throw NetworkError.httpError(statusCode: 400, message: wrapper.message ?? "Failed to create account")
            }
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
        }
    }
}
