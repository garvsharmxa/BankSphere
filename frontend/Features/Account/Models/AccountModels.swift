import Foundation

struct BankAccount: Codable, Identifiable {
    let id: String
    let accountNumber: String
    let customerId: String
    let accountType: String // "SAVINGS" or "CURRENT"
    var balance: Double
    let currency: String
    let status: String // "ACTIVE" or "BLOCKED"
    let createdAt: String
}
