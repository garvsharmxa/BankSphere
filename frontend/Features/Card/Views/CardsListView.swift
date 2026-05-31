import SwiftUI

struct CardsListView: View {
    @EnvironmentObject var dashboardViewModel: DashboardViewModel
    @Environment(\.colorScheme) var systemScheme
    
    @State private var isLoading = false
    @State private var errorMessage: String? = nil
    
    // Card modification sheets
    @State private var selectedChangePinCard: BankCard? = nil
    @State private var newPin = ""
    @State private var showCreateCardSheet = false
    @State private var createCardType = "DEBIT"
    @State private var createCardPin = "1234"
    @State private var createCardAccountId = ""
    
    var body: some View {
        ZStack {
            Theme.Colors.background(isDark: isDark)
                .ignoresSafeArea()
            
            VStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        headerSection
                        
                        cardsCarousel
                        
                        if let error = errorMessage {
                            Text(error)
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundColor(Theme.Colors.danger)
                                .padding(.horizontal)
                        }
                        
                        if !dashboardViewModel.cards.isEmpty {
                            cardManagementOptions
                        }
                    }
                    .padding(.horizontal, Theme.Layout.padding)
                }
                
                // Request Card Button
                CustomButton(
                    title: "Order New Card",
                    isLoading: isLoading,
                    style: .outlined,
                    isDark: isDark
                ) {
                    if let primary = dashboardViewModel.primaryAccount {
                        createCardAccountId = primary.id
                        showCreateCardSheet = true
                    } else {
                        errorMessage = "Please open a bank account first."
                    }
                }
                .padding(Theme.Layout.padding)
            }
        }
        .navigationTitle("Card Management")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $selectedChangePinCard) { card in
            changePinSheet(card: card)
        }
        .sheet(isPresented: $showCreateCardSheet) {
            orderCardSheet
        }
    }
    
    private var isDark: Bool {
        systemScheme == .dark
    }
    
    // MARK: - Subviews
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Cards")
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
            Text("Lock cards, update PIN security, and view limits.")
                .font(.system(size: 14, design: .rounded))
                .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
        }
        .padding(.top, 10)
    }
    
    private var cardsCarousel: some View {
        Group {
            if dashboardViewModel.cards.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "creditcard.trianglebadge.exclamationmark")
                        .font(.system(size: 44))
                        .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
                    Text("No Cards Found")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
                    Text("Request a card below to begin spending.")
                        .font(.system(size: 12, design: .rounded))
                        .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
                .background(Theme.Colors.cardBackground(isDark: isDark))
                .cornerRadius(12)
            } else {
                TabView {
                    ForEach(dashboardViewModel.cards) { card in
                        BankingCardView(
                            cardNumber: card.cardNumber,
                            cardHolderName: card.cardHolderName,
                            expirationDate: card.expirationDate,
                            cvv: card.cvv,
                            cardType: card.cardType,
                            status: card.status,
                            gradientStyle: card.cardType == "CREDIT" ? .gold : .sunset,
                            isDark: isDark
                        )
                        .padding(.horizontal, 4)
                        .padding(.vertical, 8)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .always))
                .frame(height: 230)
            }
        }
    }
    
    private var cardManagementOptions: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("SECURITY SETTINGS")
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
            
            VStack(spacing: 0) {
                ForEach(dashboardViewModel.cards) { card in
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("\(card.cardType) Card (•••• \(String(card.cardNumber.suffix(4))))")
                                    .font(.system(size: 15, weight: .bold, design: .rounded))
                                    .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
                                Text(card.status == "ACTIVE" ? "Card is active for purchase" : "Locked")
                                    .font(.system(size: 12, design: .rounded))
                                    .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
                            }
                            
                            Spacer()
                            
                            Toggle("", isOn: Binding(
                                get: { card.status == "ACTIVE" },
                                set: { newValue in
                                    Task {
                                        await toggleCardStatus(card: card, isActive: newValue)
                                    }
                                }
                            ))
                            .toggleStyle(SwitchToggleStyle(tint: Theme.Colors.accent))
                        }
                        
                        HStack {
                            Button(action: {
                                selectedChangePinCard = card
                            }) {
                                HStack {
                                    Image(systemName: "key.fill")
                                    Text("Change PIN")
                                }
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundColor(Theme.Colors.primary)
                            }
                            
                            Spacer()
                        }
                        .padding(.top, 4)
                        
                        if card.id != dashboardViewModel.cards.last?.id {
                            Divider()
                                .background(Theme.Colors.border(isDark: isDark))
                                .padding(.vertical, 8)
                        }
                    }
                    .padding(.vertical, 12)
                }
            }
            .padding(.horizontal, 16)
            .background(Theme.Colors.cardBackground(isDark: isDark))
            .cornerRadius(Theme.Layout.cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Layout.cornerRadius)
                    .stroke(Theme.Colors.border(isDark: isDark), lineWidth: 1)
            )
        }
    }
    
    // MARK: - PIN Update Sheet
    private func changePinSheet(card: BankCard) -> some View {
        ZStack {
            Theme.Colors.background(isDark: isDark)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Text("Change PIN")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
                    .padding(.top, 20)
                
                CustomTextField(
                    title: "ENTER NEW 4-DIGIT PIN",
                    placeholder: "e.g. 4321",
                    text: $newPin,
                    iconName: "lock.shield",
                    keyboardType: .numberPad,
                    isDark: isDark
                )
                .padding()
                .background(Theme.Colors.cardBackground(isDark: isDark))
                .cornerRadius(12)
                
                CustomButton(
                    title: "Save New PIN",
                    isLoading: isLoading,
                    style: .filled,
                    isDark: isDark
                ) {
                    Task {
                        await updatePin(card: card)
                    }
                }
                
                Spacer()
            }
            .padding(.horizontal, Theme.Layout.padding)
        }
    }
    
    // MARK: - Order Card Sheet
    private var orderCardSheet: some View {
        ZStack {
            Theme.Colors.background(isDark: isDark)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Text("Order Card")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
                    .padding(.top, 20)
                
                VStack(spacing: 20) {
                    // Type picker
                    VStack(alignment: .leading, spacing: 8) {
                        Text("CARD TYPE")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
                        
                        Picker("Card Type", selection: $createCardType) {
                            Text("Debit").tag("DEBIT")
                            Text("Credit").tag("CREDIT")
                        }
                        .pickerStyle(SegmentedPickerStyle())
                    }
                    
                    // Bank Account Picker
                    VStack(alignment: .leading, spacing: 8) {
                        Text("LINKED ACCOUNT")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
                        
                        Picker("Linked Account", selection: $createCardAccountId) {
                            ForEach(dashboardViewModel.accounts) { acc in
                                Text("\(acc.accountType) (\(acc.accountNumber))").tag(acc.id)
                            }
                        }
                        .pickerStyle(MenuPickerStyle())
                        .padding(.vertical, 8)
                    }
                    
                    CustomTextField(
                        title: "CARD PIN (4 DIGITS)",
                        placeholder: "1234",
                        text: $createCardPin,
                        iconName: "key.fill",
                        keyboardType: .numberPad,
                        isDark: isDark
                    )
                }
                .padding()
                .background(Theme.Colors.cardBackground(isDark: isDark))
                .cornerRadius(12)
                
                CustomButton(
                    title: "Issue New Card",
                    isLoading: isLoading,
                    style: .filled,
                    isDark: isDark
                ) {
                    Task {
                        await orderCard()
                    }
                }
                Spacer()
            }
            .padding(.horizontal, Theme.Layout.padding)
        }
    }
    
    // MARK: - Logic
    private func toggleCardStatus(card: BankCard, isActive: Bool) async {
        isLoading = true
        errorMessage = nil
        let newStatus = isActive ? "ACTIVE" : "BLOCKED"
        
        do {
            let wrapper: GatewayResponse<BankCard> = try await NetworkManager.shared.request(
                urlPath: APIEndpoints.updateCardStatus(cardId: card.id, status: newStatus),
                method: "PATCH",
                useAuth: true
            )
            
            if wrapper.success {
                // Refresh dashboard to display modified card state
                await dashboardViewModel.fetchDashboardData()
            } else {
                throw NetworkError.httpError(statusCode: 400, message: wrapper.message ?? "Failed to toggle card")
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
    
    private func updatePin(card: BankCard) async {
        guard newPin.count == 4, Int(newPin) != nil else {
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let wrapper: GatewayResponse<BankCard> = try await NetworkManager.shared.request(
                urlPath: APIEndpoints.updateCardPin(cardId: card.id, newPin: newPin),
                method: "PATCH",
                useAuth: true
            )
            
            if wrapper.success {
                await dashboardViewModel.fetchDashboardData()
                newPin = ""
                selectedChangePinCard = nil
            } else {
                throw NetworkError.httpError(statusCode: 400, message: wrapper.message ?? "Failed to change PIN")
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
    
    private func orderCard() async {
        guard createCardPin.count == 4, Int(createCardPin) != nil else { return }
        guard let customerId = KeychainManager.shared.customerId else { return }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let body: [String: Any] = [
                "accountId": createCardAccountId,
                "customerId": customerId,
                "cardType": createCardType,
                "pin": createCardPin
            ]
            
            let wrapper: GatewayResponse<BankCard> = try await NetworkManager.shared.request(
                urlPath: APIEndpoints.createCard,
                method: "POST",
                body: body,
                useAuth: true
            )
            
            if wrapper.success {
                await dashboardViewModel.fetchDashboardData()
                showCreateCardSheet = false
            } else {
                throw NetworkError.httpError(statusCode: 400, message: wrapper.message ?? "Failed to order card")
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
