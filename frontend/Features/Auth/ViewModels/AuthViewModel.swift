import Foundation
import SwiftUI
import Combine

@MainActor
class AuthViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var firstName = ""
    @Published var lastName = ""
    @Published var phoneNumber = ""
    @Published var address = ""
    
    @Published var isLoading = false
    @Published var errorMessage: String? = nil
    @Published var isAuthenticated = false
    @Published var needCustomerProfile = false
    
    // Biometric authentication state
    @Published var isBiometricsAvailable = false
    
    init() {
        checkBiometrics()
        checkAutoLogin()
    }
    
    func checkBiometrics() {
        isBiometricsAvailable = BiometricAuthManager.shared.isBiometricsAvailable
    }
    
    func checkAutoLogin() {
        if KeychainManager.shared.accessToken != nil && KeychainManager.shared.customerId != nil {
            self.isAuthenticated = true
        }
    }
    
    func login() async {
        guard !email.isEmpty && !password.isEmpty else {
            errorMessage = "Email and Password are required"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let body = ["email": email, "password": password]
            let wrapper: GatewayResponse<AuthResponseDTO> = try await NetworkManager.shared.request(
                urlPath: APIEndpoints.login,
                method: "POST",
                body: body,
                useAuth: false
            )
            
            guard let authData = wrapper.data else {
                throw NetworkError.noData
            }
            
            // Save to Keychain
            KeychainManager.shared.accessToken = authData.accessToken
            KeychainManager.shared.refreshToken = authData.refreshToken
            KeychainManager.shared.userId = authData.userId
            
            // Fetch customer profile from CustomerService by Email
            try await syncCustomerProfile(email: authData.email, firstName: authData.firstName ?? "", lastName: authData.lastName ?? "")
            
            isLoading = false
            withAnimation {
                self.isAuthenticated = true
            }
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
        }
    }
    
    func register() async {
        guard !email.isEmpty && !password.isEmpty && !firstName.isEmpty && !lastName.isEmpty else {
            errorMessage = "All fields are required"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            // 1. Register User in authService
            let registerBody = [
                "firstName": firstName,
                "lastName": lastName,
                "email": email,
                "password": password
            ]
            let _: GatewayResponse<UserResponse> = try await NetworkManager.shared.request(
                urlPath: APIEndpoints.register,
                method: "POST",
                body: registerBody,
                useAuth: false
            )
            
            // 2. Perform Login to obtain JWT
            let loginBody = ["email": email, "password": password]
            let loginWrapper: GatewayResponse<AuthResponseDTO> = try await NetworkManager.shared.request(
                urlPath: APIEndpoints.login,
                method: "POST",
                body: loginBody,
                useAuth: false
            )
            
            guard let authData = loginWrapper.data else {
                throw NetworkError.noData
            }
            
            KeychainManager.shared.accessToken = authData.accessToken
            KeychainManager.shared.refreshToken = authData.refreshToken
            KeychainManager.shared.userId = authData.userId
            
            // 3. Create Customer Profile in CustomerService
            let customerBody = [
                "firstName": firstName,
                "lastName": lastName,
                "email": email,
                "phoneNumber": phoneNumber.isEmpty ? "+1000000000" : phoneNumber,
                "address": address.isEmpty ? "BankSphere Customer Address" : address
            ]
            
            let custWrapper: GatewayResponse<CustomerDTO> = try await NetworkManager.shared.request(
                urlPath: APIEndpoints.customers,
                method: "POST",
                body: customerBody,
                useAuth: true
            )
            
            guard let customer = custWrapper.data else {
                throw NetworkError.noData
            }
            
            KeychainManager.shared.customerId = customer.id
            
            // 4. Create Initial Bank Account automatically
            let accountBody: [String: Any] = [
                "customerId": customer.id,
                "accountType": "SAVINGS",
                "balance": 1000.0, // Complimentary starter balance
                "currency": "USD"
            ]
            
            let _: GatewayResponse<AccountDTO> = try await NetworkManager.shared.request(
                urlPath: APIEndpoints.accounts,
                method: "POST",
                body: accountBody,
                useAuth: true
            )
            
            isLoading = false
            withAnimation {
                self.isAuthenticated = true
            }
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
        }
    }
    
    func loginWithBiometrics() async {
        guard isBiometricsAvailable else { return }
        
        let success = try? await BiometricAuthManager.shared.authenticateUser()
        if success == true {
            checkAutoLogin()
            if !isAuthenticated {
                errorMessage = "No saved session found. Please log in with password first."
            }
        }
    }
    
    func logout() {
        let refresh = KeychainManager.shared.refreshToken
        KeychainManager.shared.clearAll()
        CacheManager.shared.clearAll()
        
        self.isAuthenticated = false
        
        // Log out on backend asynchronously
        Task {
            if let refresh = refresh {
                let body = ["refreshToken": refresh]
                let _: GatewayResponse<ObjectDTO>? = try? await NetworkManager.shared.request(
                    urlPath: APIEndpoints.logout,
                    method: "POST",
                    body: body,
                    useAuth: false
                )
            }
        }
    }
    
    // Sync Customer profile helper
    private func syncCustomerProfile(email: String, firstName: String, lastName: String) async throws {
        do {
            let custWrapper: GatewayResponse<CustomerDTO> = try await NetworkManager.shared.request(
                urlPath: APIEndpoints.customerByEmail(email: email),
                method: "GET",
                useAuth: true
            )
            if let customer = custWrapper.data {
                KeychainManager.shared.customerId = customer.id
            } else {
                try await createFallbackCustomer(email: email, firstName: firstName, lastName: lastName)
            }
        } catch {
            // Profile not found, let's create it
            try await createFallbackCustomer(email: email, firstName: firstName, lastName: lastName)
        }
    }
    
    private func createFallbackCustomer(email: String, firstName: String, lastName: String) async throws {
        let customerBody = [
            "firstName": firstName.isEmpty ? "User" : firstName,
            "lastName": lastName.isEmpty ? "Customer" : lastName,
            "email": email,
            "phoneNumber": "+1234567890",
            "address": "Generic App Customer Address"
        ]
        
        let custWrapper: GatewayResponse<CustomerDTO> = try await NetworkManager.shared.request(
            urlPath: APIEndpoints.customers,
            method: "POST",
            body: customerBody,
            useAuth: true
        )
        
        if let customer = custWrapper.data {
            KeychainManager.shared.customerId = customer.id
            
            // Create default starter account
            let accountBody: [String: Any] = [
                "customerId": customer.id,
                "accountType": "SAVINGS",
                "balance": 1000.0,
                "currency": "USD"
            ]
            let _: GatewayResponse<AccountDTO> = try await NetworkManager.shared.request(
                urlPath: APIEndpoints.accounts,
                method: "POST",
                body: accountBody,
                useAuth: true
            )
        }
    }
}

// Supporting Backend DTO structs
struct CustomerDTO: Codable {
    let id: String
    let firstName: String
    let lastName: String
    let email: String
    let phoneNumber: String
    let address: String
    let kycId: String?
}

struct AccountDTO: Codable {
    let id: String
    let accountNumber: String
    let customerId: String
    let accountType: String
    let balance: Double
    let currency: String
    let status: String
    let createdAt: String
}

struct ObjectDTO: Codable {}
