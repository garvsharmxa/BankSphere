import Foundation

struct UserResponse: Codable {
    let id: String
    let firstName: String
    let lastName: String
    let email: String
    let roles: [String]?
}

struct AuthResponse: Codable {
    let accessToken: String
    let refreshToken: String
    let userId: String
    let email: String
    let firstName: String?
    let lastName: String?
    let roles: [String]?
}
