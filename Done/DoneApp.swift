//
//  DoneApp.swift
//  Done
//
//  Created by Tristan on 3/24/26.
//

import SwiftUI
// Removed Observation as it's for @Observable, which is iOS 17+.
// The AuthManager is now ObservableObject, which uses Combine (imported in AuthManager.swift)

@main
struct DoneApp: App {
    // For ObservableObject, use @StateObject for owned objects or observe directly.
    // Since AuthManager.shared is a singleton, we can either:
    // 1. Declare it as a @StateObject or @ObservedObject in a view (if it's passed around)
    // 2. Or, for a top-level singleton, directly reference its @Published properties and SwiftUI will react.
    //    However, to make the root view react to changes in AuthManager, we need to explicitly observe it.
    //    Using @StateObject for the singleton instance ensures the view hierarchy observes it correctly.
    @StateObject private var auth = AuthManager.shared

    var body: some Scene {
        WindowGroup {
            if auth.isAuthenticated {
                MainTabView()
                    .environmentObject(auth)
            } else {
                LoginView()
                    .environmentObject(auth)
            }
        }
    }
}

