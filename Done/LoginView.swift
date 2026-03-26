//
//  LoginView.swift
//  Done
//

import SwiftUI
import Observation // Keep Observation import, but @Observable is not used in this file. Will be removed from DoneApp if target is 15.6

struct LoginView: View {
    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var errorText: String? = nil

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 80))
                // Removed .gradient to support iOS 15.6
                .foregroundStyle(.indigo) 

            Text("Welcome to done.")
                .font(.title2.bold())

            VStack(spacing: 16) {
                TextField("Email", text: $email)
                    .textFieldStyle(.roundedBorder)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                SecureField("Password", text: $password)
                    .textFieldStyle(.roundedBorder)
            }
            .padding(.horizontal)

            if let errorText {
                Text(errorText)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            Button {
                Task {
                    isLoading = true; errorText = nil
                    do {
                        let token = try await APIService.shared.login(email: email, password: password)
                        await MainActor.run { AuthManager.shared.token = token }
                    } catch {
                        errorText = "Login failed. Please check your credentials."
                    }
                    isLoading = false
                }
            } label: {
                if isLoading { ProgressView() } else { Text("Login").bold().frame(maxWidth: .infinity) }
            }
            .buttonStyle(.borderedProminent)
            .tint(.indigo)
            .padding(.horizontal)
            .disabled(isLoading || email.isEmpty)
        }
        .padding()
    }
}

