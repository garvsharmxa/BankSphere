import SwiftUI

struct AccountActionView: View {
    enum ActionType {
        case deposit
        case withdraw
        
        var title: String {
            switch self {
            case .deposit: return "Deposit Funds"
            case .withdraw: return "Withdraw Funds"
            }
        }
        
        var description: String {
            switch self {
            case .deposit: return "Add money directly to your account balance."
            case .withdraw: return "Securely withdraw money from your account balance."
            }
        }
    }
    
    let actionType: ActionType
    let account: BankAccount?
    
    @EnvironmentObject var dashboardViewModel: DashboardViewModel
    @Environment(\.colorScheme) var systemScheme
    @Environment(\.dismiss) var dismiss
    
    @State private var amount = ""
    @State private var isLoading = false
    @State private var errorMessage: String? = nil
    @State private var successMessage: String? = nil
    
    var body: some View {
        ZStack {
            Theme.Colors.background(isDark: isDark)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                if let success = successMessage {
                    // Success View State
                    successStateView(message: success)
                } else {
                    // Action Form State
                    actionFormView
                }
            }
            .padding(.horizontal, Theme.Layout.padding)
        }
        .navigationTitle(actionType.title)
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var isDark: Bool {
        systemScheme == .dark
    }
    
    // MARK: - Action Form Subview
    private var actionFormView: some View {
        VStack(spacing: 24) {
            VStack(spacing: 8) {
                Text(actionType.title)
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
                Text(actionType.description)
                    .font(.system(size: 14, design: .rounded))
                    .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 20)
            
            // Selected Account Info
            if let account = account {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(account.accountType)
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundColor(Theme.Colors.primary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Theme.Colors.primary.opacity(0.1))
                            .cornerRadius(6)
                        Spacer()
                        Text("Balance: $\(String(format: "%.2f", account.balance))")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
                    }
                    Text("Acc No: \(account.accountNumber)")
                        .font(.system(size: 13, design: .rounded))
                        .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
                }
                .padding()
                .background(Theme.Colors.cardBackground(isDark: isDark))
                .cornerRadius(Theme.Layout.innerCornerRadius)
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.Layout.innerCornerRadius)
                        .stroke(Theme.Colors.border(isDark: isDark), lineWidth: 1)
                )
            } else {
                Text("No active account selected.")
                    .font(.system(size: 14, design: .rounded))
                    .foregroundColor(Theme.Colors.danger)
            }
            
            // Amount input
            CustomTextField(
                title: "ENTER AMOUNT ($)",
                placeholder: "0.00",
                text: $amount,
                iconName: "dollarsign.circle.fill",
                keyboardType: .decimalPad,
                isDark: isDark
            )
            
            if let error = errorMessage {
                Text(error)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(Theme.Colors.danger)
                    .multilineTextAlignment(.center)
            }
            
            Spacer()
            
            CustomButton(
                title: actionType == .deposit ? "Deposit Now" : "Confirm Withdrawal",
                isLoading: isLoading,
                style: .filled,
                isDark: isDark
            ) {
                Task {
                    await performAction()
                }
            }
        }
    }
    
    // MARK: - Success Subview
    private func successStateView(message: String) -> some View {
        VStack(spacing: 24) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(Theme.Colors.accent.opacity(0.15))
                    .frame(width: 100, height: 100)
                
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 64))
                    .foregroundColor(Theme.Colors.accent)
            }
            
            VStack(spacing: 8) {
                Text("Transaction Success")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
                
                Text(message)
                    .font(.system(size: 15, design: .rounded))
                    .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            Spacer()
            
            CustomButton(
                title: "Return to Dashboard",
                style: .filled,
                isDark: isDark
            ) {
                dismiss()
            }
            .padding(.bottom, 20)
        }
    }
    
    // MARK: - Logic
    private func performAction() async {
        guard let account = account else {
            errorMessage = "No account available"
            return
        }
        guard let value = Double(amount), value > 0 else {
            errorMessage = "Please enter a valid amount greater than zero"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let urlString = actionType == .deposit ? 
                APIEndpoints.deposit(accountId: account.id, amount: value) : 
                APIEndpoints.withdraw(accountId: account.id, amount: value)
            
            // Perform POST query-based deposit or withdraw
            let wrapper: GatewayResponse<AccountDTO> = try await NetworkManager.shared.request(
                urlPath: urlString,
                method: "POST",
                useAuth: true
            )
            
            if wrapper.success {
                // Refresh dashboard data
                await dashboardViewModel.fetchDashboardData()
                
                isLoading = false
                withAnimation {
                    successMessage = actionType == .deposit ? 
                        "Successfully deposited $\(String(format: "%.2f", value)) into account \(account.accountNumber)." : 
                        "Successfully withdrew $\(String(format: "%.2f", value)) from account \(account.accountNumber)."
                }
            } else {
                throw NetworkError.httpError(statusCode: 400, message: wrapper.message ?? "Transaction failed")
            }
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
        }
    }
}
