import SwiftUI

struct Beneficiary: Codable, Identifiable {
    var id = UUID()
    let name: String
    let accountNumber: String
    let bankName: String
}

struct TransferView: View {
    @EnvironmentObject var dashboardViewModel: DashboardViewModel
    @Environment(\.colorScheme) var systemScheme
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedSourceAccount: BankAccount? = nil
    @State private var targetAccountId = ""
    @State private var amount = ""
    @State private var description = "Transfer from BankSphere App"
    
    // Beneficiary state
    @State private var beneficiaries: [Beneficiary] = []
    @State private var showAddBeneficiarySheet = false
    @State private var newBenName = ""
    @State private var newBenAccNum = ""
    @State private var newBenBank = ""
    
    @State private var isLoading = false
    @State private var errorMessage: String? = nil
    @State private var successReceipt: String? = nil
    
    var body: some View {
        ZStack {
            Theme.Colors.background(isDark: isDark)
                .ignoresSafeArea()
            
            VStack {
                if let receipt = successReceipt {
                    successReceiptView(receipt: receipt)
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            headerSection
                            
                            sourceAccountSection
                            
                            beneficiaryListSection
                            
                            transferDetailsSection
                            
                            if let error = errorMessage {
                                Text(error)
                                    .font(.system(size: 14, weight: .medium, design: .rounded))
                                    .foregroundColor(Theme.Colors.danger)
                                    .multilineTextAlignment(.center)
                                    .frame(maxWidth: .infinity)
                            }
                            
                            Spacer().frame(height: 20)
                        }
                        .padding(.horizontal, Theme.Layout.padding)
                    }
                    
                    CustomButton(
                        title: "Initiate Transfer",
                        isLoading: isLoading,
                        style: .filled,
                        isDark: isDark
                    ) {
                        Task {
                            await executeTransfer()
                        }
                    }
                    .padding(Theme.Layout.padding)
                }
            }
        }
        .navigationTitle("Transfer Funds")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            loadBeneficiaries()
            if selectedSourceAccount == nil {
                selectedSourceAccount = dashboardViewModel.primaryAccount
            }
        }
        .sheet(isPresented: $showAddBeneficiarySheet) {
            addBeneficiarySheet
        }
    }
    
    private var isDark: Bool {
        systemScheme == .dark
    }
    
    // MARK: - Subviews
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Send Money")
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
            Text("Transfer money instantly to any BankSphere account ID.")
                .font(.system(size: 14, design: .rounded))
                .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
        }
        .padding(.top, 10)
    }
    
    private var sourceAccountSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("SOURCE ACCOUNT")
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
            
            Picker("Source Account", selection: $selectedSourceAccount) {
                ForEach(dashboardViewModel.accounts) { acc in
                    Text("\(acc.accountType) - $\(String(format: "%.2f", acc.balance))").tag(acc as BankAccount?)
                }
            }
            .pickerStyle(MenuPickerStyle())
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.Colors.cardBackground(isDark: isDark))
            .cornerRadius(Theme.Layout.innerCornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Layout.innerCornerRadius)
                    .stroke(Theme.Colors.border(isDark: isDark), lineWidth: 1)
            )
        }
    }
    
    private var beneficiaryListSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("RECENT BENEFICIARIES")
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
                Spacer()
                Button(action: { showAddBeneficiarySheet = true }) {
                    HStack(spacing: 4) {
                        Image(systemName: "plus")
                        Text("Add")
                    }
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                }
            }
            
            if beneficiaries.isEmpty {
                Text("No saved beneficiaries. Tap Add to create one.")
                    .font(.system(size: 13, design: .rounded))
                    .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
                    .padding(.vertical, 8)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(beneficiaries) { ben in
                            Button(action: {
                                targetAccountId = ben.accountNumber
                            }) {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(ben.name)
                                        .font(.system(size: 13, weight: .bold, design: .rounded))
                                        .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
                                        .lineLimit(1)
                                    Text(ben.bankName)
                                        .font(.system(size: 10, design: .rounded))
                                        .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
                                }
                                .padding(12)
                                .frame(width: 120, alignment: .leading)
                                .background(targetAccountId == ben.accountNumber ? Theme.Colors.primary.opacity(0.12) : Theme.Colors.cardBackground(isDark: isDark))
                                .cornerRadius(8)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(targetAccountId == ben.accountNumber ? Theme.Colors.primary : Theme.Colors.border(isDark: isDark), lineWidth: 1)
                                )
                            }
                        }
                    }
                }
            }
        }
    }
    
    private var transferDetailsSection: some View {
        VStack(spacing: 16) {
            CustomTextField(
                title: "RECIPIENT ACCOUNT ID",
                placeholder: "Enter Target Account UUID",
                text: $targetAccountId,
                iconName: "person.badge.shield.checkmark.fill",
                isDark: isDark
            )
            
            CustomTextField(
                title: "TRANSFER AMOUNT ($)",
                placeholder: "0.00",
                text: $amount,
                iconName: "dollarsign.circle.fill",
                keyboardType: .decimalPad,
                isDark: isDark
            )
            
            CustomTextField(
                title: "DESCRIPTION / REFERENCE",
                placeholder: "e.g. Utility payment",
                text: $description,
                iconName: "square.and.pencil",
                isDark: isDark
            )
        }
        .padding()
        .background(Theme.Colors.cardBackground(isDark: isDark))
        .cornerRadius(Theme.Layout.cornerRadius)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Layout.cornerRadius)
                .stroke(Theme.Colors.border(isDark: isDark), lineWidth: 1)
        )
    }
    
    private func successReceiptView(receipt: String) -> some View {
        VStack(spacing: 24) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(Theme.Colors.accent.opacity(0.15))
                    .frame(width: 100, height: 100)
                
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 64))
                    .foregroundColor(Theme.Colors.accent)
            }
            
            VStack(spacing: 8) {
                Text("Transfer Successful")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
                
                Text(receipt)
                    .font(.system(size: 15, design: .rounded))
                    .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            Spacer()
            
            CustomButton(
                title: "Return to Home",
                style: .filled,
                isDark: isDark
            ) {
                dismiss()
            }
            .padding(.bottom, 20)
        }
        .padding(.horizontal, Theme.Layout.padding)
    }
    
    // MARK: - Add Beneficiary Sheet
    private var addBeneficiarySheet: some View {
        ZStack {
            Theme.Colors.background(isDark: isDark)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Text("New Beneficiary")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
                    .padding(.top, 20)
                
                VStack(spacing: 16) {
                    CustomTextField(
                        title: "BENEFICIARY NAME",
                        placeholder: "e.g. John Doe",
                        text: $newBenName,
                        iconName: "person.fill",
                        isDark: isDark
                    )
                    
                    CustomTextField(
                        title: "ACCOUNT NUMBER / UUID",
                        placeholder: "Enter Account ID",
                        text: $newBenAccNum,
                        iconName: "creditcard.fill",
                        isDark: isDark
                    )
                    
                    CustomTextField(
                        title: "BANK NAME",
                        placeholder: "e.g. BankSphere Standard",
                        text: $newBenBank,
                        iconName: "building.columns.fill",
                        isDark: isDark
                    )
                }
                .padding()
                .background(Theme.Colors.cardBackground(isDark: isDark))
                .cornerRadius(12)
                
                HStack(spacing: 16) {
                    CustomButton(
                        title: "Cancel",
                        style: .outlined,
                        isDark: isDark
                    ) {
                        showAddBeneficiarySheet = false
                    }
                    
                    CustomButton(
                        title: "Save Beneficiary",
                        style: .filled,
                        isDark: isDark
                    ) {
                        saveNewBeneficiary()
                    }
                }
                Spacer()
            }
            .padding(.horizontal, Theme.Layout.padding)
        }
    }
    
    // MARK: - Logic & Operations
    private func loadBeneficiaries() {
        if let data = UserDefaults.standard.data(forKey: "saved_beneficiaries"),
           let list = try? JSONDecoder().decode([Beneficiary].self, from: data) {
            self.beneficiaries = list
        } else {
            // Populate defaults
            let sample = [
                Beneficiary(name: "Jane Smith", accountNumber: "a1b2c3d4-e5f6-7a8b-9c0d-1e2f3a4b5c6d", bankName: "BankSphere"),
                Beneficiary(name: "Robert Johnson", accountNumber: "f6e5d4c3-b2a1-0f9e-8d7c-6b5a4f3e2d1c", bankName: "BankSphere Partner")
            ]
            self.beneficiaries = sample
            saveBeneficiariesList(sample)
        }
    }
    
    private func saveBeneficiariesList(_ list: [Beneficiary]) {
        if let data = try? JSONEncoder().encode(list) {
            UserDefaults.standard.set(data, forKey: "saved_beneficiaries")
        }
    }
    
    private func saveNewBeneficiary() {
        guard !newBenName.isEmpty && !newBenAccNum.isEmpty && !newBenBank.isEmpty else { return }
        let ben = Beneficiary(name: newBenName, accountNumber: newBenAccNum, bankName: newBenBank)
        beneficiaries.append(ben)
        saveBeneficiariesList(beneficiaries)
        
        // Reset sheet variables
        newBenName = ""
        newBenAccNum = ""
        newBenBank = ""
        showAddBeneficiarySheet = false
    }
    
    private func executeTransfer() async {
        guard let source = selectedSourceAccount else {
            errorMessage = "Please choose a source account"
            return
        }
        guard !targetAccountId.isEmpty else {
            errorMessage = "Please enter a target account ID"
            return
        }
        guard let value = Double(amount), value > 0 else {
            errorMessage = "Please enter a valid transfer amount"
            return
        }
        guard source.balance >= value else {
            errorMessage = "Insufficient funds in chosen source account"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let body: [String: Any] = [
                "amount": value,
                "transactionType": "TRANSFER",
                "description": description,
                "targetAccountId": targetAccountId
            ]
            
            // Invoke transaction creation endpoint on TransactionService via Gateway Route 5
            let wrapper: GatewayResponse<BankTransaction> = try await NetworkManager.shared.request(
                urlPath: APIEndpoints.createTransaction(accountId: source.id),
                method: "POST",
                body: body,
                useAuth: true
            )
            
            if wrapper.success {
                // Refresh dashboard to display new balance and transaction history
                await dashboardViewModel.fetchDashboardData()
                
                isLoading = false
                withAnimation {
                    successReceipt = "Successfully transferred $\(String(format: "%.2f", value)) to account \(targetAccountId). ID: \(wrapper.data?.id ?? "N/A")"
                }
            } else {
                throw NetworkError.httpError(statusCode: 400, message: wrapper.message ?? "Transfer failed")
            }
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
        }
    }
}
extension BankAccount: Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    static func == (lhs: BankAccount, rhs: BankAccount) -> Bool {
        lhs.id == rhs.id
    }
}
