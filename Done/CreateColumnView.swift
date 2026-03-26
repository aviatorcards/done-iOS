// CreateColumnView.swift

import SwiftUI

struct CreateColumnView: View {
    @Environment(\.dismiss) var dismiss
    @State private var columnTitle: String = ""
    @State private var isLoading: Bool = false
    @State private var errorMessage: String? = nil
    let boardID: String // The ID of the board to which the column will be added
    var onCompletion: ((Column) -> Void)? // Callback to pass the new column to the parent view

    var body: some View {
        NavigationStack {
            Form {
                Section("Column Details") {
                    TextField("Column Title", text: $columnTitle)
                }

                if let errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }
            }
            .navigationTitle("New Column")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        Task { await createColumn() }
                    }
                    .disabled(columnTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isLoading)
                }
            }
            .overlay {
                if isLoading {
                    ProgressView()
                }
            }
        }
    }

    private func createColumn() async {
        isLoading = true
        errorMessage = nil
        do {
            // We need an API function to create a column. Let's assume APIService has one.
            // For now, we'll use a placeholder.
            // let newColumn = try await APIService.shared.createColumn(boardID: boardID, title: columnTitle)
            // For demonstration purposes, let's create a mock column
            let mockColumn = Column(id: UUID().uuidString, title: columnTitle, position: 0, cards: []) // Position needs to be handled by API
            
            // Simulate API call delay
            try await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
            
            onCompletion?(mockColumn) // Call the completion handler with the new column
            dismiss() // Close the sheet upon success
        } catch {
            errorMessage = "Failed to create column: \(error.localizedDescription)"
            print("Create Column Error: \(error)")
        }
        isLoading = false
    }
}
