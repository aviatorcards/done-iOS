// ProfileView.swift
import SwiftUI

struct ProfileView: View {
    @State private var user: User?
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var showingDeleteConfirmation = false
    @State private var isExporting = false
    @EnvironmentObject var authManager: AuthManager

    // Computed property to get the full avatar URL
    private var fullAvatarURL: URL? {
        guard let avatarPath = user?.avatarUrl else { return nil }
        // Assuming APIService.shared.baseURL is correctly configured and avatarPath is relative
        return URL(string: avatarPath, relativeTo: APIService.shared.baseURL)?.appendingPathComponent("") // Ensure it's a valid URL
    }

    var body: some View {
        NavigationView {
            // Removed ZStyle wrapper as it doesn't add much here.
            // If it's for styling, consider applying styles directly.
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
                .overlay { // Use overlay for content to keep background
                    if isLoading {
                        ProgressView("Loading profile...")
                    } else if let user = user {
                        ScrollView {
                            VStack(spacing: 24) {
                                // Avatar Section
                                avatarSection(user: user)
                                    .padding(.top, 40)

                                // Stats/Info Section
                                accountInformationSection(user: user)

                                // Data Management
                                privacyAndDataSection()

                                // Actions Section
                                sessionSection()

                                Spacer().frame(height: 40)
                            }
                        }
                    } else if let error = errorMessage {
                        errorSection(error: error)
                    }
                }
                .navigationTitle("Profile")
                .onAppear {
                    loadProfile()
                }
                .alert(isPresented: $showingDeleteConfirmation) {
                    Alert(
                        title: Text("Delete Account?"),
                        message: Text("This action cannot be undone. All your boards and data will be permanently deleted."),
                        primaryButton: .destructive(Text("Delete")) {
                            deleteAccount()
                        },
                        secondaryButton: .cancel()
                    )
                }
        }
    }

    // MARK: - Sections

    @ViewBuilder
    private func avatarSection(user: User) -> some View {
        VStack(spacing: 16) {
            // Use computed fullAvatarURL
            if let url = fullAvatarURL {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                            .frame(width: 120, height: 120)
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 120, height: 120)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.accentColor, lineWidth: 2))
                            .shadow(radius: 5)
                    case .failure:
                        DefaultAvatarView(username: user.username)
                    @unknown default:
                        EmptyView()
                    }
                }
            } else {
                DefaultAvatarView(username: user.username)
            }

            VStack(spacing: 4) {
                Text(user.displayName ?? user.username)
                    .font(.title).bold()
                Text(user.email)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
    }

    @ViewBuilder
    private func accountInformationSection(user: User) -> some View {
        VStack(spacing: 0) {
            SectionHeader(title: "Account Information")
            ProfileRow(icon: "person.fill", title: "Username", value: user.username)
            Divider().padding(.leading, 56)
            ProfileRow(icon: "envelope.fill", title: "Email", value: user.email)
            if let displayName = user.displayName {
                Divider().padding(.leading, 56)
                ProfileRow(icon: "star.fill", title: "Display Name", value: displayName)
            }
        }
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(12)
        .padding(.horizontal)
    }

    @ViewBuilder
    private func privacyAndDataSection() -> some View {
        VStack(spacing: 0) {
            SectionHeader(title: "Privacy & Data")
            Button(action: exportData) {
                HStack {
                    Image(systemName: "square.and.arrow.up")
                        .foregroundColor(.accentColor)
                        .frame(width: 32, height: 32)
                        .background(Color.accentColor.opacity(0.1))
                        .cornerRadius(8)

                    Text("Export Data")
                        .foregroundColor(.primary)

                    Spacer()

                    if isExporting {
                        ProgressView()
                    } else {
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding()
            }
            .disabled(isExporting)

            Divider().padding(.leading, 56)

            Button(action: { showingDeleteConfirmation = true }) {
                HStack {
                    Image(systemName: "trash.fill")
                        .foregroundColor(.red)
                        .frame(width: 32, height: 32)
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(8)

                    Text("Delete Account")
                        .foregroundColor(.red)

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
            }
        }
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(12)
        .padding(.horizontal)
    }

    @ViewBuilder
    private func sessionSection() -> some View {
        VStack(spacing: 0) {
            SectionHeader(title: "Session")
            Button(action: {
                authManager.logout()
            }) {
                HStack {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                        .foregroundColor(.red)
                        .frame(width: 32, height: 32)
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(8)

                    Text("Log Out")
                        .foregroundColor(.red)
                    Spacer()
                }
                .padding()
            }
        }
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(12)
        .padding(.horizontal)
    }

    @ViewBuilder
    private func errorSection(error: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundColor(.orange)
            Text(error)
                .multilineTextAlignment(.center)
            Button("Retry") {
                loadProfile()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }


    // MARK: - Actions

    private func loadProfile() {
        isLoading = true
        errorMessage = nil

        Task {
            do {
                // Assuming APIService.shared.fetchUserProfile() returns a User object
                let profile = try await APIService.shared.fetchUserProfile()
                await MainActor.run {
                    self.user = profile
                    self.isLoading = false
                }
            } catch {
                print("Profile load error: \(error)")
                await MainActor.run {
                    // Consider more specific error handling if API provides it
                    self.errorMessage = "Failed to load profile. Please try again later."
                    self.isLoading = false
                }
            }
        }
    }

    private func exportData() {
        isExporting = true
        Task {
            do {
                // Assuming APIService.shared.exportData() returns something or just succeeds
                _ = try await APIService.shared.exportData()
                // In a real app, we'd save this to a file or share it
                await MainActor.run {
                    self.isExporting = false
                    // Show success feedback to the user
                    self.errorMessage = "Data exported successfully!" // Or use a Toast/Snackbar
                }
            } catch {
                await MainActor.run {
                    self.isExporting = false
                    self.errorMessage = "Export failed: \(error.localizedDescription)"
                }
            }
        }
    }

    private func deleteAccount() {
        Task {
            do {
                try await APIService.shared.deleteAccount()
                await MainActor.run {
                    authManager.logout()
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "Delete failed: \(error.localizedDescription)"
                }
            }
        }
    }
}

// MARK: - Helper Views

struct SectionHeader: View {
    let title: String

    var body: some View {
        HStack {
            Text(title.uppercased())
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(.secondary)
            Spacer()
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
    }
}

struct DefaultAvatarView: View {
    let username: String

    var body: some View {
        ZStack {
            Circle()
                .fill(LinearGradient(colors: [.accentColor, .accentColor.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 120, height: 120)

            Text(String(username.prefix(1)).uppercased())
                .font(.system(size: 48, weight: .bold, design: .rounded))
                .foregroundColor(.white)
        }
        .shadow(radius: 5)
    }
}

struct ProfileRow: View {
    let icon: String
    let title: String
    let value: String
    var showChevron: Bool = false

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .foregroundColor(.accentColor)
                .frame(width: 32, height: 32)
                .background(Color.accentColor.opacity(0.1))
                .cornerRadius(8)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.body)
            }

            Spacer()

            if showChevron {
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
    }
}

// MARK: - Preview

#Preview {
    ProfileView()
        .environmentObject(AuthManager.shared)
}
