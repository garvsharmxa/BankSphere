import Foundation

struct BankTransaction: Codable, Identifiable {
    let id: String
    let accountId: String
    let amount: Double
    let transactionType: String // "DEBIT", "CREDIT", "TRANSFER", "DEPOSIT", "WITHDRAWAL"
    let description: String
    let targetAccountId: String?
    let status: String // "SUCCESS", "FAILED"
    let transactionDate: String
}
