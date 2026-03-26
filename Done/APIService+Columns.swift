// APIService+Columns.swift

import Foundation

extension APIService {
    func createColumn(boardID: String, title: String) async throws -> Column {
        guard let token = AuthManager.shared.token else {
            throw URLError(.userAuthenticationRequired)
        }

        // Changed to use appendingPathComponent for iOS 15.6 compatibility
        guard let baseUrl = URL(string: baseURL.absoluteString) else { throw URLError(.badURL) }
        let url = baseUrl
            .appendingPathComponent("boards")
            .appendingPathComponent(boardID)
            .appendingPathComponent("columns")

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.allHTTPHeaderFields = [
            "Accept": "application/json",
            "Content-Type": "application/json",
            "Authorization": "Bearer \(token)"
        ]

        let body: [String: Any] = ["title": title]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        if !(200...299).contains(httpResponse.statusCode) {
            if let bodyString = String(data: data, encoding: .utf8) {
                print("Create Column API Error (\(httpResponse.statusCode)): \(bodyString)")
            }
            throw URLError(.badServerResponse)
        }

        return try decoder.decode(Column.self, from: data)
    }
    
    func updateColumn(column: Column) async throws -> Column {
        guard let token = AuthManager.shared.token else {
            throw URLError(.userAuthenticationRequired)
        }

        // Changed to use appendingPathComponent for iOS 15.6 compatibility
        guard let baseUrl = URL(string: baseURL.absoluteString) else { throw URLError(.badURL) }
        let url = baseUrl
            .appendingPathComponent("columns")
            .appendingPathComponent(column.id)

        var request = URLRequest(url: url)
        request.httpMethod = "PUT" // Or PATCH, depending on your API
        request.allHTTPHeaderFields = [
            "Accept": "application/json",
            "Content-Type": "application/json",
            "Authorization": "Bearer \(token)"
        ]

        let body: [String: Any] = [
            "title": column.title,
            "position": column.position
            // Add other updatable fields if available
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        if !(200...299).contains(httpResponse.statusCode) {
            if let bodyString = String(data: data, encoding: .utf8) {
                print("Update Column API Error (\(httpResponse.statusCode)): \(bodyString)")
            }
            throw URLError(.badServerResponse)
        }

        return try decoder.decode(Column.self, from: data)
    }
    
    // Need a delete column function if you plan to implement that
}

