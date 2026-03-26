import Foundation

// Define APIError and ErrorResponse here if they are not defined elsewhere
enum APIError: Error {
    case invalidURL
    case requestFailed(statusCode: Int)
    case decodingFailed
    case unauthorized
    case serverError(message: String)
    case unknown
}

struct ErrorResponse: Codable {
    let error: Bool
    let reason: String?
}

class APIService {
    static let shared = APIService()
    
    // Use let for baseURL if it's fixed, or var if it can change
    let baseURL: URL? = URL(string: "YOUR_API_BASE_URL") // <<< REPLACE WITH YOUR ACTUAL BASE URL
    
    private var authToken: String? = nil // Or managed by AuthManager

    private init() {} // Singleton pattern

    // Function to set auth token
    func setAuthToken(_ token: String?) {
        self.authToken = token
    }

    // Helper to create authenticated requests
    // This method should be defined in your main APIService.swift file
    func createAuthenticatedRequest(url: URL, method: String, body: [String: Any]? = nil) throws -> URLRequest {
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        if let token = authToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        if let body = body {
            let jsonData = try JSONSerialization.data(withJSONObject: body, options: [])
            request.httpBody = jsonData
        }
        
        return request
    }
    
    // MARK: - User Operations (Example)
    func fetchUserProfile() async throws -> User {
        // ... implementation for fetching user profile ...
        // This would use createAuthenticatedRequest and URLSession
        guard let url = baseURL?.appendingPathComponent("/users/me") else {
            throw APIError.invalidURL
        }
        let request = try createAuthenticatedRequest(url: url, method: "GET")
        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.requestFailed(statusCode: -1)
        }

        guard httpResponse.statusCode == 200 else {
            if httpResponse.statusCode == 404 {
                 throw APIError.requestFailed(statusCode: 404) // Specific for "Not Found"
            }
            throw APIError.requestFailed(statusCode: httpResponse.statusCode)
        }

        let decoder = JSONDecoder()
        // decoder.dateDecodingStrategy = .iso8601 // if your User model has dates
        
        do {
            return try decoder.decode(User.self, from: data)
        } catch {
            print("Error decoding user profile: \(error)")
            throw APIError.decodingFailed
        }
    }
    
    // Add other shared APIService methods here (like login, logout, etc.)
    
    // ... other shared methods
}
