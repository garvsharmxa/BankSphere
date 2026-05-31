import SwiftUI

struct DashboardView: View {
    @StateObject var viewModel = DashboardViewModel()
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.colorScheme) var systemScheme
    
    @State private var isNotificationsPresented = false
    @State private var isProfilePresented = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Theme.Colors.background(isDark: isDark)
                    .ignoresSafeArea()
                
                if viewModel.isLoading {
                    DashboardSkeletonView(isDark: isDark)
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 28) {
                            headerView
                            balanceHeroCard
                            quickActionsGrid
                            accountsSection
                            cardsSection
                            recentTransactionsSection
                            Spacer().frame(height: 30)
                        }
                        .padding(.horizontal, Theme.Layout.padding)
                    }
                    .refreshable {
                        await viewModel.fetchDashboardData(isManualPull: true)
                    }
                }
            }
            .task {
                await viewModel.fetchDashboardData()
            }
            .navigationDestination(isPresented: $isNotificationsPresented) {
                NotificationListView()
            }
            .navigationDestination(isPresented: $isProfilePresented) {
                ProfileView().environmentObject(authViewModel)
            }
        }
    }
    
    private var isDark: Bool { systemScheme == .dark }
    
    // MARK: - Header
    private var headerView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Welcome back,")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
                
                Button(action: { isProfilePresented = true }) {
                    HStack(spacing: 6) {
                        Text(viewModel.userName)
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
                        Image(systemName: "chevron.right")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(Theme.Colors.primary)
                    }
                }
            }
            
            Spacer()
            
            Button(action: { isNotificationsPresented = true }) {
                ZStack {
                    Circle()
                        .fill(Theme.Colors.cardBackground(isDark: isDark))
                        .frame(width: 48, height: 48)
                        .shadow(color: Theme.Shadows.elevated(isDark: isDark), radius: 8, x: 0, y: 3)
                    
                    Image(systemName: "bell.fill")
                        .font(.system(size: 18))
                        .foregroundColor(Theme.Colors.primary)
                    
                    if viewModel.unreadNotificationCount > 0 {
                        Circle()
                            .fill(Theme.Colors.danger)
                            .frame(width: 10, height: 10)
                            .offset(x: 10, y: -10)
                    }
                }
            }
        }
        .padding(.top, 10)
    }
    
    // MARK: - Balance Hero
    private var balanceHeroCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text("TOTAL BALANCE")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundColor(.white.opacity(0.7))
                        .tracking(1.5)
                    
                    HStack(alignment: .firstTextBaseline, spacing: 3) {
                        Text("$")
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundColor(.white.opacity(0.8))
                        
                        Text(String(format: "%.2f", viewModel.totalBalance))
                            .font(.system(size: 40, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                    }
                }
                
                Spacer()
                
                // Decorative circles
                ZStack {
                    Circle()
                        .fill(.white.opacity(0.08))
                        .frame(width: 80, height: 80)
                    Circle()
                        .fill(.white.opacity(0.08))
                        .frame(width: 50, height: 50)
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.title3)
                        .foregroundColor(.white.opacity(0.6))
                }
            }
            
            if let error = viewModel.errorMessage {
                HStack(spacing: 6) {
                    Image(systemName: "icloud.slash")
                        .font(.system(size: 11))
                    Text(error)
                        .font(.system(size: 11, design: .rounded))
                }
                .foregroundColor(.white.opacity(0.8))
            }
            
            // Account pills
            if !viewModel.accounts.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(viewModel.accounts) { account in
                            HStack(spacing: 6) {
                                Circle()
                                    .fill(.white.opacity(0.3))
                                    .frame(width: 6, height: 6)
                                Text("\(account.accountType) • $\(String(format: "%.0f", account.balance))")
                                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                                    .foregroundColor(.white.opacity(0.9))
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(.white.opacity(0.15))
                            .cornerRadius(20)
                        }
                    }
                }
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            ZStack {
                Theme.Gradients.tealDeep
                
                // Decorative overlay blobs
                Circle()
                    .fill(.white.opacity(0.05))
                    .frame(width: 200, height: 200)
                    .offset(x: 120, y: -60)
                
                Circle()
                    .fill(.white.opacity(0.04))
                    .frame(width: 120, height: 120)
                    .offset(x: -100, y: 80)
            }
            .clipped()
        )
        .cornerRadius(Theme.Layout.cornerRadius)
        .shadow(color: Theme.Colors.primary.opacity(0.25), radius: 20, x: 0, y: 10)
    }
    
    // MARK: - Quick Actions
    private var quickActionsGrid: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Quick Actions")
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
            
            HStack(spacing: 12) {
                quickActionPill(title: "Send", icon: "paperplane.fill", color: Theme.Colors.primary, destination: AnyView(TransferView().environmentObject(viewModel)))
                quickActionPill(title: "Deposit", icon: "arrow.down.circle.fill", color: Theme.Colors.accent, destination: AnyView(AccountActionView(actionType: .deposit, account: viewModel.primaryAccount).environmentObject(viewModel)))
                quickActionPill(title: "Withdraw", icon: "arrow.up.circle.fill", color: Theme.Colors.warning, destination: AnyView(AccountActionView(actionType: .withdraw, account: viewModel.primaryAccount).environmentObject(viewModel)))
                quickActionPill(title: "Cards", icon: "creditcard.fill", color: Theme.Colors.secondary, destination: AnyView(CardsListView().environmentObject(viewModel)))
            }
        }
    }
    
    private func quickActionPill(title: String, icon: String, color: Color, destination: AnyView) -> some View {
        NavigationLink(destination: destination) {
            VStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(color.opacity(0.12))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(color)
                }
                
                Text(title)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Theme.Colors.cardBackground(isDark: isDark))
            .cornerRadius(Theme.Layout.innerCornerRadius)
            .shadow(color: Theme.Shadows.card(isDark: isDark), radius: 8, x: 0, y: 3)
        }
        .buttonStyle(AnimatedButtonStyle())
    }
    
    // MARK: - Accounts Section
    private var accountsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Bank Accounts")
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
                Spacer()
                NavigationLink(destination: CreateAccountView().environmentObject(viewModel)) {
                    HStack(spacing: 4) {
                        Image(systemName: "plus.circle.fill")
                        Text("Add")
                    }
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.Colors.primary)
                }
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(viewModel.accounts) { account in
                        VStack(alignment: .leading, spacing: 14) {
                            HStack {
                                Text(account.accountType)
                                    .font(.system(size: 11, weight: .bold, design: .rounded))
                                    .foregroundColor(Theme.Colors.primary)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(Theme.Colors.primaryUltraLight)
                                    .cornerRadius(8)
                                
                                Spacer()
                                
                                Circle()
                                    .fill(account.status == "ACTIVE" ? Theme.Colors.accent : Theme.Colors.danger)
                                    .frame(width: 8, height: 8)
                            }
                            
                            Text(account.accountNumber.prefix(8) + "••••")
                                .font(.system(size: 13, weight: .medium, design: .monospaced))
                                .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
                            
                            Text("$\(String(format: "%.2f", account.balance))")
                                .font(.system(size: 22, weight: .bold, design: .rounded))
                                .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
                        }
                        .padding(18)
                        .frame(width: 180)
                        .background(Theme.Colors.cardBackground(isDark: isDark))
                        .cornerRadius(Theme.Layout.innerCornerRadius)
                        .shadow(color: Theme.Shadows.card(isDark: isDark), radius: 8, x: 0, y: 4)
                    }
                }
            }
        }
    }
    
    // MARK: - Cards Section
    private var cardsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("My Cards")
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
                Spacer()
                NavigationLink("View All", destination: CardsListView().environmentObject(viewModel))
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.Colors.primary)
            }
            
            if viewModel.cards.isEmpty {
                NavigationLink(destination: CardsListView().environmentObject(viewModel)) {
                    HStack(spacing: 14) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Theme.Colors.primaryUltraLight)
                                .frame(width: 50, height: 50)
                            Image(systemName: "creditcard.and.123")
                                .font(.title3)
                                .foregroundColor(Theme.Colors.primary)
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("No Cards Linked")
                                .font(.system(size: 15, weight: .bold, design: .rounded))
                                .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
                            Text("Tap to order your first debit or credit card")
                                .font(.system(size: 12, design: .rounded))
                                .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
                    }
                    .padding(18)
                    .background(Theme.Colors.cardBackground(isDark: isDark))
                    .cornerRadius(Theme.Layout.cornerRadius)
                    .shadow(color: Theme.Shadows.card(isDark: isDark), radius: 8, x: 0, y: 4)
                }
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(viewModel.cards) { card in
                            BankingCardView(
                                cardNumber: card.cardNumber,
                                cardHolderName: card.cardHolderName,
                                expirationDate: card.expirationDate,
                                cvv: card.cvv,
                                cardType: card.cardType,
                                status: card.status,
                                gradientStyle: card.cardType == "CREDIT" ? .gold : .cobalt,
                                isDark: isDark
                            )
                            .frame(width: 300)
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Recent Transactions
    private var recentTransactionsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Recent Activity")
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
            
            if viewModel.transactions.isEmpty {
                VStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(Theme.Colors.primaryUltraLight)
                            .frame(width: 64, height: 64)
                        Image(systemName: "clock.badge.checkmark")
                            .font(.system(size: 26))
                            .foregroundColor(Theme.Colors.primary)
                    }
                    Text("No Activity Yet")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(Theme.Colors.textPrimary(isDark: isDark))
                    Text("Your transactions will appear here.")
                        .font(.system(size: 13, design: .rounded))
                        .foregroundColor(Theme.Colors.textSecondary(isDark: isDark))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 36)
                .background(Theme.Colors.cardBackground(isDark: isDark))
                .cornerRadius(Theme.Layout.cornerRadius)
                .shadow(color: Theme.Shadows.card(isDark: isDark), radius: 8, x: 0, y: 4)
            } else {
                VStack(spacing: 0) {
                    ForEach(viewModel.transactions.prefix(5)) { txn in
                        TransactionRowView(
                            title: txn.description.isEmpty ? "Fund Transfer" : txn.description,
                            description: txn.transactionType,
                            amount: txn.amount,
                            transactionType: txn.transactionType,
                            status: txn.status,
                            date: ISO8601DateFormatter().date(from: txn.transactionDate) ?? Date(),
                            isDark: isDark
                        )
                        
                        if txn.id != viewModel.transactions.prefix(5).last?.id {
                            Divider()
                                .background(Theme.Colors.border(isDark: isDark))
                                .padding(.leading, 56)
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 8)
                .background(Theme.Colors.cardBackground(isDark: isDark))
                .cornerRadius(Theme.Layout.cornerRadius)
                .shadow(color: Theme.Shadows.card(isDark: isDark), radius: 8, x: 0, y: 4)
            }
        }
    }
}
