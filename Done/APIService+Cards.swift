// APIService+Cards.swift

import Foundation

extension APIService {
    func createCard(columnID: String, boardID: String, title: String, description: String, priority: String) async throws -> Card {
        guard let token = AuthManager.shared.token else {
            throw URLError(.userAuthenticationRequired)
        }

        // Changed to use appendingPathComponent for iOS 15.6 compatibility
        guard let baseUrl = URL(string: baseURL.absoluteString) else { throw URLError(.badURL) }
        let url = baseUrl
            .appendingPathComponent("boards")
            .appendingPathComponent(boardID)
            .appendingPathComponent("columns")
            .appendingPathComponent(columnID)
            .appendingPathComponent("cards")

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.allHTTPHeaderFields = [
            "Accept": "application/json",
            "Content-Type": "application/json",
            "Authorization": "Bearer \(token)"
        ]

        let body: [String: Any] = [
            "title": title,
            "description": description,
            "priority": priority
            // Position will be determined by the API or should be sent if needed
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        if !(200...299).contains(httpResponse.statusCode) {
            if let bodyString = String(data: data, encoding: .utf8) {
                print("Create Card API Error (\(httpResponse.statusCode)): \(bodyString)")
            }
            throw URLError(.badServerResponse)
        }

        return try decoder.decode(Card.self, from: data)
    }
    
    func updateCard(card: Card, columnID: String, boardID: String) async throws -> Card {
        guard let token = AuthManager.shared.token else {
            throw URLError(.userAuthenticationRequired)
        }

        // Changed to use appendingPathComponent for iOS 15.6 compatibility
        guard let baseUrl = URL(string: baseURL.absoluteString) else { throw URLError(.badURL) }
        let url = baseUrl
            .appendingPathComponent("boards")
            .appendingPathComponent(boardID)
            .appendingPathComponent("columns")
            .appendingPathComponent(columnID)
            .appendingPathComponent("cards")
            .appendingPathComponent(card.id)

        var request = URLRequest(url: url)
        request.httpMethod = "PUT" // Or PATCH
        request.allHTTPHeaderFields = [
            "Accept": "application/json",
            "Content-Type": "application/json",
            "Authorization": "Bearer \(token)"
        ]

        let body: [String: Any] = [
            "title": card.title,
            "description": card.description,
            "priority": card.priority,
            "position": card.position
            // Add other updatable fields
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        if !(200...299).contains(httpResponse.statusCode) {
            if let bodyString = String(data: data, encoding: .utf8) {
                print("Update Card API Error (\(httpResponse.statusCode)): \(bodyString)")
            }
            throw URLError(.badServerResponse)
        }

        return try decoder.decode(Card.self, from: data)
    }
}

