import Foundation
import SwiftData

@Model
final class CachedUser {
    @Attribute(.unique) var id: String
    var firstName: String
    var lastName: String
    var email: String
    var phoneNumber: String
    var address: String
    var kycId: String?
    
    init(id: String, firstName: String, lastName: String, email: String, phoneNumber: String, address: String, kycId: String?) {
        self.id = id
        self.firstName = firstName
        self.lastName = lastName
        self.email = email
        self.phoneNumber = phoneNumber
        self.address = address
        self.kycId = kycId
    }
}

@Model
final class CachedAccount {
    @Attribute(.unique) var id: String
    var customerId: String
    var accountNumber: String
    var accountType: String
    var balance: Double
    var currency: String
    var status: String
    var createdAt: Date
    
    init(id: String, customerId: String, accountNumber: String, accountType: String, balance: Double, currency: String, status: String, createdAt: Date) {
        self.id = id
        self.customerId = customerId
        self.accountNumber = accountNumber
        self.accountType = accountType
        self.balance = balance
        self.currency = currency
        self.status = status
        self.createdAt = createdAt
    }
}

@Model
final class CachedCard {
    @Attribute(.unique) var id: String
    var accountId: String
    var customerId: String
    var cardNumber: String
    var cardHolderName: String
    var expirationDate: String
    var cvv: String
    var cardType: String
    var pin: String
    var status: String
    var createdAt: Date
    
    init(id: String, accountId: String, customerId: String, cardNumber: String, cardHolderName: String, expirationDate: String, cvv: String, cardType: String, pin: String, status: String, createdAt: Date) {
        self.id = id
        self.accountId = accountId
        self.customerId = customerId
        self.cardNumber = cardNumber
        self.cardHolderName = cardHolderName
        self.expirationDate = expirationDate
        self.cvv = cvv
        self.cardType = cardType
        self.pin = pin
        self.status = status
        self.createdAt = createdAt
    }
}

@Model
final class CachedTransaction {
    @Attribute(.unique) var id: String
    var accountId: String
    var amount: Double
    var transactionType: String
    var desc: String
    var targetAccountId: String?
    var status: String
    var transactionDate: Date
    
    init(id: String, accountId: String, amount: Double, transactionType: String, desc: String, targetAccountId: String?, status: String, transactionDate: Date) {
        self.id = id
        self.accountId = accountId
        self.amount = amount
        self.transactionType = transactionType
        self.desc = desc
        self.targetAccountId = targetAccountId
        self.status = status
        self.transactionDate = transactionDate
    }
}

@MainActor
class CacheManager {
    static let shared = CacheManager()
    
    var container: ModelContainer?
    
    private init() {
        do {
            container = try ModelContainer(for: CachedUser.self, CachedAccount.self, CachedCard.self, CachedTransaction.self)
        } catch {
            print("Failed to initialize SwiftData ModelContainer: \(error.localizedDescription)")
        }
    }
    
    var context: ModelContext? {
        container?.mainContext
    }
    
    // MARK: - User Operations
    func saveUser(_ user: CachedUser) {
        guard let context = context else { return }
        // Delete old users to maintain single user profile
        try? context.delete(model: CachedUser.self)
        context.insert(user)
        try? context.save()
    }
    
    func fetchUser() -> CachedUser? {
        guard let context = context else { return nil }
        let descriptor = FetchDescriptor<CachedUser>()
        return try? context.fetch(descriptor).first
    }
    
    // MARK: - Account Operations
    func saveAccounts(_ accounts: [CachedAccount]) {
        guard let context = context else { return }
        // Fetch existing accounts to update or delete outdated ones
        let descriptor = FetchDescriptor<CachedAccount>()
        if let existing = try? context.fetch(descriptor) {
            for item in existing {
                context.delete(item)
            }
        }
        for account in accounts {
            context.insert(account)
        }
        try? context.save()
    }
    
    func fetchAccounts() -> [CachedAccount] {
        guard let context = context else { return [] }
        let descriptor = FetchDescriptor<CachedAccount>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        return (try? context.fetch(descriptor)) ?? []
    }
    
    // MARK: - Card Operations
    func saveCards(_ cards: [CachedCard]) {
        guard let context = context else { return }
        let descriptor = FetchDescriptor<CachedCard>()
        if let existing = try? context.fetch(descriptor) {
            for item in existing {
                context.delete(item)
            }
        }
        for card in cards {
            context.insert(card)
        }
        try? context.save()
    }
    
    func fetchCards() -> [CachedCard] {
        guard let context = context else { return [] }
        let descriptor = FetchDescriptor<CachedCard>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        return (try? context.fetch(descriptor)) ?? []
    }
    
    // MARK: - Transaction Operations
    func saveTransactions(_ transactions: [CachedTransaction]) {
        guard let context = context else { return }
        let descriptor = FetchDescriptor<CachedTransaction>()
        if let existing = try? context.fetch(descriptor) {
            for item in existing {
                context.delete(item)
            }
        }
        for transaction in transactions {
            context.insert(transaction)
        }
        try? context.save()
    }
    
    func fetchTransactions() -> [CachedTransaction] {
        guard let context = context else { return [] }
        let descriptor = FetchDescriptor<CachedTransaction>(sortBy: [SortDescriptor(\.transactionDate, order: .reverse)])
        return (try? context.fetch(descriptor)) ?? []
    }
    
    func clearAll() {
        guard let context = context else { return }
        try? context.delete(model: CachedUser.self)
        try? context.delete(model: CachedAccount.self)
        try? context.delete(model: CachedCard.self)
        try? context.delete(model: CachedTransaction.self)
        try? context.save()
    }
}
