// EditColumnView.swift

import SwiftUI

struct EditColumnView: View {
    @Environment(\.dismiss) var dismiss
    @State var column: Column // Make it @State so we can modify it locally
    @State private var isLoading: Bool = false
    @State private var errorMessage: String? = nil
    var onCompletion: ((Column) -> Void)? // Callback to pass the updated column back

    var body: some View {
        // Replaced NavigationStack with NavigationView for iOS 15.6 compatibility
        NavigationView {
            Form {
                Section("Column Details") {
                    TextField("Column Title", text: $column.title)
                    // Add other editable fields if any
                }

                if let errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }
            }
            .navigationTitle("Edit Column")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task { await saveColumn() }
                    }
                    .disabled(column.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isLoading)
                }
            }
            .overlay {
                if isLoading {
                    ProgressView()
                }
            }
        }
    }

    private func saveColumn() async {
        isLoading = true
        errorMessage = nil
        do {
            let updatedColumn = try await APIService.shared.updateColumn(column: column)
            onCompletion?(updatedColumn) // Pass the updated column back
            dismiss()
        } catch {
            errorMessage = "Failed to save column: \(error.localizedDescription)"
            print("Edit Column Error: \(error)")
        }
        isLoading = false
    }
}

