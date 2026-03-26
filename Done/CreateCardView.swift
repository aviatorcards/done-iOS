// CreateCardView.swift

import SwiftUI

struct CreateCardView: View {
    @Environment(\.dismiss) var dismiss
    @State private var cardTitle: String = ""
    @State private var cardDescription: String = ""
    @State private var cardPriority: String = "Low" // Default priority
    @State private var isLoading: Bool = false
    @State private var errorMessage: String? = nil
    
    let columnID: String
    let boardID: String // Needed for the API call
    var onCompletion: ((Card) -> Void)? // Callback to pass the new card to the parent view

    let priorities = ["Low", "Medium", "High", "Urgent"]

    var body: some View {
        if #available(iOS 16.0, *) {
            NavigationStack {
                Form {
                    Section("Card Details") {
                        TextField("Title", text: $cardTitle)
                        TextEditor(text: $cardDescription)
                            .frame(minHeight: 100)
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.gray.opacity(0.2), lineWidth: 1))
                        
                        Picker("Priority", selection: $cardPriority) {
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
                .navigationTitle("New Card")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") {
                            dismiss()
                        }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Create") {
                            Task { await createCard() }
                        }
                        .disabled(cardTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isLoading)
                    }
                }
                .overlay {
                    if isLoading {
                        ProgressView()
                    }
                }
            }
        } else {
            // Fallback on earlier versions
        }
    }

    private func createCard() async {
        isLoading = true
        errorMessage = nil
        do {
            // Assuming APIService has a createCard function
            let newCard = try await APIService.shared.createCard(
                columnID: columnID,
                boardID: boardID,
                title: cardTitle,
                description: cardDescription,
                priority: cardPriority
            )
            onCompletion?(newCard) // Call the completion handler with the new card
            dismiss() // Close the sheet upon success
        } catch {
            errorMessage = "Failed to create card: \(error.localizedDescription)"
            print("Create Card Error: \(error)")
        }
        isLoading = false
    }
}
