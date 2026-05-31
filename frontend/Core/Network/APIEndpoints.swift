import Foundation

struct APIEndpoints {
    static let gatewayUrl = "http://localhost:8090"
    
    // MARK: - Auth (AUTHSERVICE)
    static let register = "\(gatewayUrl)/auth/register"
    static let login = "\(gatewayUrl)/auth/login"
    static let refreshToken = "\(gatewayUrl)/auth/refresh"
    static let logout = "\(gatewayUrl)/auth/logout"
    static let changePassword = "\(gatewayUrl)/auth/change-password"
    
    // MARK: - Customer (CUSTOMERSERVICE)
    static let customers = "\(gatewayUrl)/customers"
    static func customerDetails(id: String) -> String {
        return "\(customers)/\(id)/details"
    }
    static func customerById(id: String) -> String {
        return "\(customers)/\(id)"
    }
    static func customerByEmail(email: String) -> String {
        return "\(customers)/email/\(email)"
    }
    static func updateKycId(customerId: String, kycId: String) -> String {
        return "\(customers)/\(customerId)/kyc/\(kycId)"
    }
    
    // MARK: - Account (ACCOUNTSERVICE)
    static let accounts = "\(gatewayUrl)/accounts"
    static func accountById(id: String) -> String {
        return "\(accounts)/\(id)"
    }
    static func accountsByCustomer(customerId: String) -> String {
        return "\(accounts)/customer/\(customerId)"
    }
    static func deposit(accountId: String, amount: Double) -> String {
        return "\(accounts)/\(accountId)/deposit?amount=\(amount)"
    }
    static func withdraw(accountId: String, amount: Double) -> String {
        return "\(accounts)/\(accountId)/withdraw?amount=\(amount)"
    }
    static func blockAccount(accountId: String) -> String {
        return "\(accounts)/\(accountId)/block"
    }
    static func activateAccount(accountId: String) -> String {
        return "\(accounts)/\(accountId)/activate"
    }
    
    // MARK: - KYC (KYCSERVICE)
    static let kyc = "\(gatewayUrl)/kyc"
    static func createKyc(customerId: String, panNumber: String, aadharNumber: String) -> String {
        return "\(kyc)/create?customerId=\(customerId)&panNumber=\(panNumber)&aadharNumber=\(aadharNumber)"
    }
    static func kycById(id: String) -> String {
        return "\(kyc)/\(id)"
    }
    static func kycByCustomer(customerId: String) -> String {
        return "\(kyc)/customer/\(customerId)"
    }
    static func isKycVerified(customerId: String) -> String {
        return "\(kyc)/customer/\(customerId)/verified"
    }
    
    // MARK: - Cards (CARDSERVICE)
    static let cards = "\(gatewayUrl)/cards"
    static let createCard = "\(cards)/create"
    static func cardById(id: String) -> String {
        return "\(cards)/\(id)"
    }
    static func cardsByCustomer(customerId: String) -> String {
        return "\(cards)/customer/\(customerId)"
    }
    static func blockCard(cardId: String) -> String {
        return "\(cards)/\(cardId)/block"
    }
    static func updateCardPin(cardId: String, newPin: String) -> String {
        return "\(cards)/\(cardId)/update-pin?newPin=\(newPin)"
    }
    static func updateCardStatus(cardId: String, status: String) -> String {
        return "\(cards)/\(cardId)/status?status=\(status)"
    }
    
    // MARK: - Transactions (TRANSACTIONSERVICE)
    static let transactions = "\(gatewayUrl)/transactions"
    static func createTransaction(accountId: String) -> String {
        return "\(transactions)/create/\(accountId)"
    }
    static func transactionById(id: String) -> String {
        return "\(transactions)/\(id)"
    }
    static func transactionsByCustomer(customerId: String) -> String {
        return "\(transactions)/customer/\(customerId)"
    }
    static func transactionsByAccount(accountId: String) -> String {
        return "\(transactions)/account/\(accountId)"
    }
    
    // MARK: - Notifications (AUTHSERVICE via Gateway Route 8)
    static let notifications = "\(gatewayUrl)/api/notifications"
    static func notificationsList(page: Int, size: Int) -> String {
        return "\(notifications)?page=\(page)&size=\(size)"
    }
    static let unreadNotifications = "\(notifications)/unread"
    static let unreadCount = "\(notifications)/unread/count"
    static func markNotificationRead(id: String) -> String {
        return "\(notifications)/\(id)/read"
    }
    static let markAllNotificationsRead = "\(notifications)/read-all"
    
    // MARK: - HTTP Request Headers Builder
    static func headers(token: String? = nil) -> [String: String] {
        var dict = [
            "Content-Type": "application/json",
            "Accept": "application/json"
        ]
        if let token = token {
            dict["Authorization"] = "Bearer \(token)"
        }
        return dict
    }
}
