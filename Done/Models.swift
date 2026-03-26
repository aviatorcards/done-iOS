// Models.swift

import Foundation

struct User: Codable, Identifiable {
    let id: String
    let username: String
    let email: String
    let displayName: String?
    let avatarUrl: String?
}

struct Board: Codable, Identifiable {
    let id: String
    let title: String
    let formattedUpdatedAt: String?
}

struct Column: Codable, Identifiable {
    let id: String
    var title: String
    let position: Int
    var cards: [Card]?
}

// MODIFIED: Added 'isComplete' property to track card completion status.
struct Card: Codable, Identifiable, Hashable {
    let id: String
    var title: String
    var description: String
    var priority: String
    let position: Int
    var isComplete: Bool = false // Default to not complete
}

struct BoardsResponse: Codable {
    let boards: [Board]?
    let data: [Board]?

    var results: [Board] {
        boards ?? data ?? []
    }
}

struct BoardDetailResponse: Codable {
    let board: Board
    let columns: [Column]
}

struct LoginResponse: Codable {
    let token: String
}

