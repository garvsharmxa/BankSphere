import Foundation
import Security

class KeychainManager {
    static let shared = KeychainManager()
    private init() {}
    
    func save(_ value: String, forKey key: String) {
        guard let data = value.data(using: .utf8) else { return }
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: data
        ]
        
        // Delete existing item if it exists
        SecItemDelete(query as CFDictionary)
        
        // Add new item
        let status = SecItemAdd(query as CFDictionary, nil)
        if status != errSecSuccess {
            print("Keychain writing failed for key \(key) with status: \(status)")
        }
    }
    
    func read(forKey key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var dataTypeRef: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &dataTypeRef)
        
        if status == errSecSuccess, let data = dataTypeRef as? Data {
            return String(data: data, encoding: .utf8)
        }
        return nil
    }
    
    func delete(forKey key: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key
        ]
        SecItemDelete(query as CFDictionary)
    }
    
    // MARK: - App Token Helpers
    var accessToken: String? {
        get { read(forKey: "accessToken") }
        set {
            if let val = newValue {
                save(val, forKey: "accessToken")
            } else {
                delete(forKey: "accessToken")
            }
        }
    }
    
    var refreshToken: String? {
        get { read(forKey: "refreshToken") }
        set {
            if let val = newValue {
                save(val, forKey: "refreshToken")
            } else {
                delete(forKey: "refreshToken")
            }
        }
    }
    
    var userId: String? {
        get { read(forKey: "userId") }
        set {
            if let val = newValue {
                save(val, forKey: "userId")
            } else {
                delete(forKey: "userId")
            }
        }
    }
    
    var customerId: String? {
        get { read(forKey: "customerId") }
        set {
            if let val = newValue {
                save(val, forKey: "customerId")
            } else {
                delete(forKey: "customerId")
            }
        }
    }
    
    func clearAll() {
        delete(forKey: "accessToken")
        delete(forKey: "refreshToken")
        delete(forKey: "userId")
        delete(forKey: "customerId")
    }
}
