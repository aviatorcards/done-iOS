// APIService+Boards.swift
import Foundation

extension APIService {
    
    // MARK: - Board Operations
    
    /// Fetches all boards for the current user.
    func fetchBoards() async throws -> [Board] {
        guard let url = baseURL?.appendingPathComponent("/boards") else {
            throw APIError.invalidURL
        }
        
        let request = try createAuthenticatedRequest(url: url, method: "GET")
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            // Handle potential errors, e.g., 404 if no boards exist or other status codes
            let statusCode = (response as? HTTPURLResponse)?.statusCode ?? -1
            if statusCode == 404 {
                return [] // Return empty array if no boards found (common API pattern)
            }
            throw APIError.requestFailed(statusCode: statusCode)
        }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601 // Or your specific date strategy
        
        do {
            // Assuming the API returns an array of Board directly
            return try decoder.decode([Board].self, from: data)
        } catch {
            print("Error decoding boards: \(error)")
            throw APIError.decodingFailed
        }
    }

    /// Fetches a specific board by its ID.
    func fetchBoardDetail(boardID: String) async throws -> BoardDetailResponse {
        guard let url = baseURL?.appendingPathComponent("/boards/\(boardID)") else {
            throw APIError.invalidURL
        }
        
        let request = try createAuthenticatedRequest(url: url, method: "GET")
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw APIError.requestFailed(statusCode: (response as? HTTPURLResponse)?.statusCode ?? -1)
        }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        do {
            return try decoder.decode(BoardDetailResponse.self, from: data)
        } catch {
            print("Error decoding board detail: \(error)")
            throw APIError.decodingFailed
        }
    }

    /// Creates a new board.
    func createBoard(title: String) async throws -> Board {
        guard let url = baseURL?.appendingPathComponent("/boards") else {
            throw APIError.invalidURL
        }
        
        let requestBody: [String: Any] = ["title": title]
        let request = try createAuthenticatedRequest(url: url, method: "POST", body: requestBody)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 201 else {
            // Handle potential API error response
            let statusCode = (response as? HTTPURLResponse)?.statusCode ?? -1
            if let errorData = try? JSONDecoder().decode(ErrorResponse.self, from: data) {
                throw APIError.serverError(message: errorData.reason ?? "Unknown server error")
            }
            throw APIError.requestFailed(statusCode: statusCode)
        }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        do {
            // Assuming the API returns the created board object
            return try decoder.decode(Board.self, from: data)
        } catch {
            print("Error decoding created board: \(error)")
            throw APIError.decodingFailed
        }
    }
    
    /// Updates an existing board.
    /// - Parameters:
    ///   - board: The board object with updated properties.
    ///   - completion: A completion handler that receives the updated board or an error.
    func updateBoard(board: Board, completion: @escaping (Result<Board, Error>) -> Void) {
        guard let url = baseURL?.appendingPathComponent("/boards/\(board.id)") else {
            completion(.failure(APIError.invalidURL))
            return
        }
        
        // Prepare the request body. Only include fields that can be updated.
        let requestBody: [String: Any] = [
            "title": board.title
            // Add other updatable fields here if they exist and are configurable
        ]
        
        // Use async/await internally and convert to completion handler
        Task {
            do {
                let request = try createAuthenticatedRequest(url: url, method: "PUT", body: requestBody) // Or "PATCH"
                let (data, response) = try await URLSession.shared.data(for: request)
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    throw APIError.requestFailed(statusCode: -1) // Generic failure
                }
                
                guard httpResponse.statusCode == 200 else {
                    // Attempt to decode error response if available
                    if let errorData = try? JSONDecoder().decode(ErrorResponse.self, from: data) {
                        completion(.failure(APIError.serverError(message: errorData.reason ?? "Unknown server error")))
                    } else {
                        throw APIError.requestFailed(statusCode: httpResponse.statusCode)
                    }
                    return
                }
                
                let decoder = JSONDecoder()
                decoder.dateDecodingStrategy = .iso8601
                
                // Assuming the API returns the updated board object
                let updatedBoard = try decoder.decode(Board.self, from: data)
                completion(.success(updatedBoard))
                
            } catch {
                completion(.failure(error))
            }
        }
    }
    
    /// Deletes a board by its ID.
    /// - Parameters:
    ///   - boardID: The ID of the board to delete.
    ///   - completion: A completion handler indicating success or failure.
    func deleteBoard(boardID: String, completion: @escaping (Result<Void, Error>) -> Void) {
        guard let url = baseURL?.appendingPathComponent("/boards/\(boardID)") else {
            completion(.failure(APIError.invalidURL))
            return
        }
        
        // Use async/await internally and convert to completion handler
        Task {
            do {
                let request = try createAuthenticatedRequest(url: url, method: "DELETE")
                let (data, response) = try await URLSession.shared.data(for: request) // Fetch data to attempt error decoding
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    throw APIError.requestFailed(statusCode: -1)
                }
                
                // Typically, a successful delete returns 204 No Content or 200 OK
                guard httpResponse.statusCode == 200 || httpResponse.statusCode == 204 else {
                     // Attempt to decode error response if available
                    if let errorData = try? JSONDecoder().decode(ErrorResponse.self, from: data) {
                        completion(.failure(APIError.serverError(message: errorData.reason ?? "Unknown server error")))
                    } else {
                        throw APIError.requestFailed(statusCode: httpResponse.statusCode)
                    }
                    return
                }
                
                completion(.success(())) // Success with no data returned
                
            } catch {
                completion(.failure(error))
            }
        }
    }
}
