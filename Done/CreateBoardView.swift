//
//  CreateBoardView.swift
//  Done
//

import SwiftUI

struct CreateBoardView: View {
    @Environment(\.dismiss) var dismiss // To close the sheet
    @State private var boardTitle: String = ""
    @State private var isLoading: Bool = false
    @State private var errorMessage: String? = nil
    var onCompletion: ((Board) -> Void)? // Callback to pass the new board to the parent view

    var body: some View {
        // Replaced NavigationStack with NavigationView for iOS 15.6 compatibility
        NavigationView {
            Form {
                Section("Board Details") {
                    TextField("Board Title", text: $boardTitle)
                }

                if let errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }
            }
            .navigationTitle("New Board")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        Task { await createBoard() }
                    }
                    // Disable button if title is empty or creation is in progress
                    .disabled(boardTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isLoading)
                }
            }
            .overlay {
                if isLoading {
                    ProgressView()
                }
            }
        }
    }

    private func createBoard() async {
        isLoading = true
        errorMessage = nil
        do {
            let newBoard = try await APIService.shared.createBoard(title: boardTitle)
            onCompletion?(newBoard) // Call the completion handler with the new board
            dismiss() // Close the sheet upon success
        } catch {
            errorMessage = "Failed to create board: \(error.localizedDescription)"
            print("Create Board Error: \(error)")
        }
        isLoading = false
    }
}

