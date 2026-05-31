import Foundation
import SwiftUI
import Combine

@MainActor
class DashboardViewModel: ObservableObject {
    @Published var accounts: [BankAccount] = []
    @Published var cards: [BankCard] = []
    @Published var transactions: [BankTransaction] = []
    @Published var unreadNotificationCount: Int = 0
    
    @Published var isLoading = false
    @Published var isRefreshing = false
    @Published var errorMessage: String? = nil
    
    // User profile state
    @Published var userName: String = "Valued Customer"
    @Published var userEmail: String = ""
    
    init() {
        loadCachedData()
    }
    
    // 1. Load data from local SwiftData storage
    func loadCachedData() {
        let cachedUser = CacheManager.shared.fetchUser()
        if let user = cachedUser {
            self.userName = "\(user.firstName) \(user.lastName)"
            self.userEmail = user.email
        }
        
        let cachedAccounts = CacheManager.shared.fetchAccounts()
        self.accounts = cachedAccounts.map {
            BankAccount(
                id: $0.id,
                accountNumber: $0.accountNumber,
                customerId: $0.customerId,
                accountType: $0.accountType,
                balance: $0.balance,
                currency: $0.currency,
                status: $0.status,
                createdAt: ""
            )
        }
        
        let cachedCards = CacheManager.shared.fetchCards()
        self.cards = cachedCards.map {
            BankCard(
                id: $0.id,
                accountId: $0.accountId,
                customerId: $0.customerId,
                cardNumber: $0.cardNumber,
                cardHolderName: $0.cardHolderName,
                expirationDate: $0.expirationDate,
                cvv: $0.cvv,
                cardType: $0.cardType,
                pin: $0.pin,
                status: $0.status,
                createdAt: ""
            )
        }
        
        let cachedTxns = CacheManager.shared.fetchTransactions()
        self.transactions = cachedTxns.map {
            BankTransaction(
                id: $0.id,
                accountId: $0.accountId,
                amount: $0.amount,
                transactionType: $0.transactionType,
                description: $0.desc,
                targetAccountId: $0.targetAccountId,
                status: $0.status,
                transactionDate: ""
            )
        }
    }
    
    // 2. Fetch fresh data from backend APIs
    func fetchDashboardData(isManualPull: Bool = false) async {
        guard let customerId = KeychainManager.shared.customerId else { return }
        
        if isManualPull {
            isRefreshing = true
        } else if accounts.isEmpty {
            isLoading = true
        }
        
        errorMessage = nil
        
        do {
            // Concurrently fetch accounts, cards, transactions, and user info
            async let accountsTask: GatewayResponse<[BankAccount]> = NetworkManager.shared.request(
                urlPath: APIEndpoints.accountsByCustomer(customerId: customerId)
            )
            
            async let cardsTask: GatewayResponse<[BankCard]> = NetworkManager.shared.request(
                urlPath: APIEndpoints.cardsByCustomer(customerId: customerId)
            )
            
            async let txnsTask: GatewayResponse<[BankTransaction]> = NetworkManager.shared.request(
                urlPath: APIEndpoints.transactionsByCustomer(customerId: customerId)
            )
            
            async let userTask: GatewayResponse<CustomerDTO> = NetworkManager.shared.request(
                urlPath: APIEndpoints.customerById(id: customerId)
            )
            
            async let unreadTask: GatewayResponse<Int> = NetworkManager.shared.request(
                urlPath: APIEndpoints.unreadCount
            )
            
            let (accountsWrapper, cardsWrapper, txnsWrapper, userWrapper, unreadWrapper) = try await (
                accountsTask, cardsTask, txnsTask, userTask, unreadTask
            )
            
            // Extract accounts
            if let fetchedAccounts = accountsWrapper.data {
                self.accounts = fetchedAccounts
                
                // Cache accounts in SwiftData
                let cachedAccs = fetchedAccounts.map {
                    CachedAccount(
                        id: $0.id,
                        customerId: $0.customerId,
                        accountNumber: $0.accountNumber,
                        accountType: $0.accountType,
                        balance: $0.balance,
                        currency: $0.currency,
                        status: $0.status,
                        createdAt: Date()
                    )
                }
                CacheManager.shared.saveAccounts(cachedAccs)
            }
            
            // Extract cards
            if let fetchedCards = cardsWrapper.data {
                self.cards = fetchedCards
                
                // Cache cards
                let cachedCrds = fetchedCards.map {
                    CachedCard(
                        id: $0.id,
                        accountId: $0.accountId,
                        customerId: $0.customerId,
                        cardNumber: $0.cardNumber,
                        cardHolderName: $0.cardHolderName,
                        expirationDate: $0.expirationDate,
                        cvv: $0.cvv,
                        cardType: $0.cardType,
                        pin: $0.pin,
                        status: $0.status,
                        createdAt: Date()
                    )
                }
                CacheManager.shared.saveCards(cachedCrds)
            }
            
            // Extract transactions
            if let fetchedTxns = txnsWrapper.data {
                self.transactions = fetchedTxns
                
                // Cache transactions
                let cachedTxnsData = fetchedTxns.map {
                    CachedTransaction(
                        id: $0.id,
                        accountId: $0.accountId,
                        amount: $0.amount,
                        transactionType: $0.transactionType,
                        desc: $0.description,
                        targetAccountId: $0.targetAccountId,
                        status: $0.status,
                        transactionDate: Date()
                    )
                }
                CacheManager.shared.saveTransactions(cachedTxnsData)
            }
            
            // Extract user info
            if let user = userWrapper.data {
                self.userName = "\(user.firstName) \(user.lastName)"
                self.userEmail = user.email
                
                // Cache user
                let cachedUsr = CachedUser(
                    id: user.id,
                    firstName: user.firstName,
                    lastName: user.lastName,
                    email: user.email,
                    phoneNumber: user.phoneNumber,
                    address: user.address,
                    kycId: user.kycId
                )
                CacheManager.shared.saveUser(cachedUsr)
            }
            
            // Extract notifications unread count
            if let count = unreadWrapper.data {
                self.unreadNotificationCount = count
            }
            
        } catch {
            print("Dashboard API Fetch Error: \(error.localizedDescription)")
            self.errorMessage = "Failed to synchronize online data. Offline view shown."
        }
        
        isLoading = false
        isRefreshing = false
    }
    
    // Balance calculation
    var totalBalance: Double {
        accounts.reduce(0) { $0 + $1.balance }
    }
    
    var primaryAccount: BankAccount? {
        accounts.first { $0.accountType == "SAVINGS" } ?? accounts.first
    }
}
