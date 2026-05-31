import Foundation

struct BankCard: Codable, Identifiable {
    let id: String
    let accountId: String
    let customerId: String
    let cardNumber: String
    let cardHolderName: String
    let expirationDate: String
    let cvv: String
    let cardType: String // "DEBIT" or "CREDIT"
    let pin: String
    var status: String // "ACTIVE" or "BLOCKED"
    let createdAt: String
}
