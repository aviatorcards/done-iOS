//
//  MainTabView.swift
//  Done
//

import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            // Replaced NavigationStack with NavigationView
            NavigationView { DashboardView() }
                .tabItem { Label("Boards", systemImage: "square.grid.2x2") }

            ProfileView()
                .tabItem { Label("Profile", systemImage: "person.circle") }
        }
        .tint(.indigo)
    }
}

