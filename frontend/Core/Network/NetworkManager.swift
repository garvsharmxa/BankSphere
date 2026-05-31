import Foundation

enum NetworkError: LocalizedError {
    case invalidURL
    case noData
    case parsingError(Error)
    case httpError(statusCode: Int, message: String?)
    case networkFailure(Error)
    case unauthorized
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The request URL is invalid."
        case .noData:
            return "No data received from the server."
        case .parsingError(let error):
            return "Failed to parse response: \(error.localizedDescription)"
        case .httpError(let code, let message):
            if let msg = message { return msg }
            switch code {
            case 400: return "Please verify your input."
            case 401: return "Unauthorized access. Session expired."
            case 403: return "Access forbidden."
            case 404: return "API endpoint not found."
            case 429: return "Too many requests. Please try again later."
            case 500: return "Internal server error. Please try again."
            default: return "An unexpected error occurred (Code: \(code))."
            }
        case .networkFailure(let error):
            return "Network connection failed: \(error.localizedDescription)"
        case .unauthorized:
            return "Session expired. Please log in again."
        }
    }
}

class NetworkManager {
    static let shared = NetworkManager()
    private init() {}
    
    private var isRefreshing = false
    private var refreshTask: Task<String, Error>?
    
    // Core generic request function
    func request<T: Decodable>(
        urlPath: String,
        method: String = "GET",
        body: [String: Any]? = nil,
        useAuth: Bool = true
    ) async throws -> T {
        
        // 1. Prepare Request
        guard let url = URL(string: urlPath) else {
            throw NetworkError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method
        
        // 2. Fetch JWT from Keychain
        var token: String? = nil
        if useAuth {
            token = KeychainManager.shared.accessToken
        }
        
        // 3. Inject Headers
        let headers = APIEndpoints.headers(token: token)
        for (key, value) in headers {
            request.setValue(value, forHTTPHeaderField: key)
        }
        
        // 4. Encode JSON Body
        if let body = body {
            do {
                request.httpBody = try JSONSerialization.data(withJSONObject: body)
            } catch {
                throw NetworkError.parsingError(error)
            }
        }
        
        print("🚀 BankSphere API Request: [\(method)] \(urlPath)")
        
        // 5. Perform request
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            throw NetworkError.networkFailure(error)
        }
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.noData
        }
        
        print("✅ BankSphere API Response: \(httpResponse.statusCode) for \(urlPath)")
        
        // 6. Handle HTTP Status Codes
        if (200...299).contains(httpResponse.statusCode) {
            return try decodeResponse(data: data)
        } else if httpResponse.statusCode == 401 && useAuth {
            // Token expired, handle automatic token refresh
            print("🔑 Access token expired. Attempting token refresh...")
            
            do {
                let newAccessToken = try await performTokenRefresh()
                
                // Retry request with the new access token
                var retryRequest = request
                retryRequest.setValue("Bearer \(newAccessToken)", forHTTPHeaderField: "Authorization")
                
                let (retryData, retryResponse) = try await URLSession.shared.data(for: retryRequest)
                guard let retryHttpResponse = retryResponse as? HTTPURLResponse else {
                    throw NetworkError.noData
                }
                
                if (200...299).contains(retryHttpResponse.statusCode) {
                    return try decodeResponse(data: retryData)
                } else {
                    throw NetworkError.httpError(statusCode: retryHttpResponse.statusCode, message: "Retry failed after refresh")
                }
            } catch {
                // Refresh failed, notify app to log out
                print("🚨 Token refresh failed: \(error.localizedDescription). Logging out user.")
                KeychainManager.shared.clearAll()
                NotificationCenter.default.post(name: .sessionExpiredNotification, object: nil)
                throw NetworkError.unauthorized
            }
        } else {
            // Extract error message
            let errorMessage = extractErrorMessage(from: data)
            throw NetworkError.httpError(statusCode: httpResponse.statusCode, message: errorMessage)
        }
    }
    
    // MARK: - Decoding Helper
    private func decodeResponse<T: Decodable>(data: Data) throws -> T {
        do {
            let decoder = JSONDecoder()
            // Support standard Java ISO-8601 formatting or fractional seconds
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
            decoder.dateDecodingStrategy = .custom { decoder in
                let container = try decoder.singleValueContainer()
                let dateString = try container.decode(String.self)
                if let date = formatter.date(from: dateString) {
                    return date
                }
                // Fallback formatter
                let fallback = ISO8601DateFormatter()
                if let date = fallback.date(from: dateString) {
                    return date
                }
                throw DecodingError.dataCorruptedError(in: container, debugDescription: "Cannot decode date string \(dateString)")
            }
            
            return try decoder.decode(T.self, from: data)
        } catch {
            if let raw = String(data: data, encoding: .utf8) {
                print("❌ Decoding Error. Raw response: \(raw)")
            }
            throw NetworkError.parsingError(error)
        }
    }
    
    // MARK: - Token Refresh Flow
    private func performTokenRefresh() async throws -> String {
        // Use a shared task if multiple requests trigger refresh concurrently
        if let ongoingTask = refreshTask {
            return try await ongoingTask.value
        }
        
        let task = Task<String, Error> {
            guard let refreshToken = KeychainManager.shared.refreshToken else {
                throw NetworkError.unauthorized
            }
            
            guard let url = URL(string: APIEndpoints.refreshToken) else {
                throw NetworkError.invalidURL
            }
            
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.allHTTPHeaderFields = APIEndpoints.headers()
            
            let body = ["refreshToken": refreshToken]
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
            
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
                throw NetworkError.unauthorized
            }
            
            // Extract the new tokens
            // The Auth Service returns an ApiResponse containing AuthResponse structure
            let decoder = JSONDecoder()
            let wrapper = try decoder.decode(GatewayResponse<AuthResponseDTO>.self, from: data)
            
            guard let authData = wrapper.data else {
                throw NetworkError.unauthorized
            }
            
            // Save new tokens
            KeychainManager.shared.accessToken = authData.accessToken
            KeychainManager.shared.refreshToken = authData.refreshToken
            
            return authData.accessToken
        }
        
        self.refreshTask = task
        defer { self.refreshTask = nil }
        
        return try await task.value
    }
    
    private func extractErrorMessage(from data: Data) -> String? {
        if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            if let msg = json["message"] as? String {
                return msg
            } else if let error = json["error"] as? String {
                return error
            }
        }
        return nil
    }
}

// MARK: - Supporting Generic Backend DTOs
struct GatewayResponse<T: Decodable>: Decodable {
    let success: Bool
    let message: String?
    let data: T?
    let statusCode: Int?
}

struct AuthResponseDTO: Decodable {
    let accessToken: String
    let refreshToken: String
    let userId: String
    let email: String
    let firstName: String?
    let lastName: String?
    let roles: [String]?
}

// MARK: - Notifications Extension
extension NSNotification.Name {
    static let sessionExpiredNotification = NSNotification.Name("sessionExpiredNotification")
}
