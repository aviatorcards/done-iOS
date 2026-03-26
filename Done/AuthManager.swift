//
//  AuthManager.swift
//  Done
//

import Foundation
import Combine // Import Combine for ObservableObject and Published

// Change @Observable to ObservableObject and add @Published to properties that should trigger UI updates
class AuthManager: ObservableObject {
    static let shared = AuthManager()

    @Published var token: String? {
        didSet {
            if let token = token {
                UserDefaults.standard.set(token, forKey: "auth_token")
            } else {
                UserDefaults.standard.removeObject(forKey: "auth_token")
            }
        }
    }

    init() { self.token = UserDefaults.standard.string(forKey: "auth_token") }

    var isAuthenticated: Bool {
        guard let token = token else { return false }
        return !token.isEmpty
    }

    func logout() { token = nil }
}

