// EditCardView.swift

import SwiftUI

struct EditCardView: View {
    @Environment(\.dismiss) var dismiss
    @State var card: Card // Make it @State for editing
    @State private var isLoading: Bool = false
    @State private var errorMessage: String? = nil
    
    let columnID: String // Required for the API call
    let boardID: String // Required for the API call
    var onCompletion: ((Card) -> Void)? // Callback to pass the updated card back

    let priorities = ["Low", "Medium", "High", "Urgent"]

    var body: some View {
        // Replaced NavigationStack with NavigationView for iOS 15.6 compatibility
        NavigationView {
            Form {
                Section("Card Details") {
                    TextField("Title", text: $card.title)
                    TextEditor(text: $card.description)
                        .frame(minHeight: 100)
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.gray.opacity(0.2), lineWidth: 1))
                    
                    Picker("Priority", selection: $card.priority) {
                        ForEach(priorities, id: \.self) {
                            Text($0)
                        }
                    }
                }

                if let errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }
            }
            .navigationTitle("Edit Card")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task { await saveCard() }
                    }
                    .disabled(card.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isLoading)
                }
            }
            .overlay {
                if isLoading {
                    ProgressView()
                }
            }
        }
    }

    private func saveCard() async {
        isLoading = true
        errorMessage = nil
        do {
            // Assuming APIService has an updateCard function
            let updatedCard = try await APIService.shared.updateCard(card: card, columnID: columnID, boardID: boardID)
            onCompletion?(updatedCard) // Pass the updated card back
            dismiss()
        } catch {
            errorMessage = "Failed to save card: \(error.localizedDescription)"
            print("Edit Card Error: \(error)")
        }
        isLoading = false
    }
}
