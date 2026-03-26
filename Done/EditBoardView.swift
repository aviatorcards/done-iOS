// EditBoardView.swift
import SwiftUI

struct EditBoardView: View {
    @Environment(\.dismiss) var dismiss
    // Changed 'board' to @State var to allow modification of its properties
    @State var board: Board
    @State private var isLoadingUpdate: Bool = false
    @State private var updateErrorMessage: String? = nil
    @State private var showingDeleteConfirmation = false

    // Assuming boardID is still relevant for API calls, or can be derived from board.id
    let boardID: String

    // Callback for successful update or deletion (optional, but good for parent updates)
    var onBoardChanged: (() -> Void)?

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("BOARD DETAILS")) {
                    // Now editable because 'board' is @State
                    TextField("Board Title", text: $board.title)
                }

                Section {
                    Button("Save Changes") {
                        updateBoard()
                    }
                    .disabled(isLoadingUpdate || board.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                    if isLoadingUpdate {
                        ProgressView("Saving...")
                    }
                    if let errorMessage = updateErrorMessage {
                        Text(errorMessage)
                            .foregroundColor(.red)
                    }
                }

                Section {
                    Button {
                        showingDeleteConfirmation = true
                    } label: {
                        Label("Delete Board", systemImage: "trash.fill")
                            .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("Edit Board")
            .navigationBarTitleDisplayMode(.inline)
            .alert(isPresented: $showingDeleteConfirmation) {
                Alert(
                    title: Text("Delete Board?"),
                    message: Text("This action cannot be undone. Are you sure you want to delete '\(board.title)'?"),
                    primaryButton: .destructive(Text("Delete")) {
                        deleteBoard()
                    },
                    secondaryButton: .cancel()
                )
            }
        }
    }

    // Function to update the board
    private func updateBoard() {
        isLoadingUpdate = true
        updateErrorMessage = nil

        // Use the boardID passed to the view, or derive from board.id if that's more appropriate for your API
        let requestBoard = Board(id: boardID, title: board.title, formattedUpdatedAt: board.formattedUpdatedAt) // Preserve existing formattedUpdatedAt if it exists

        APIService.shared.updateBoard(board: requestBoard) { result in
            DispatchQueue.main.async {
                self.isLoadingUpdate = false
                switch result {
                case .success(let updatedBoard):
                    // Update the local state with the potentially modified board from the API
                    self.board = updatedBoard
                    onBoardChanged?() // Notify parent that board data has changed
                    dismiss() // Dismiss the view after successful update
                case .failure(let error):
                    self.updateErrorMessage = "Failed to update board: \(error.localizedDescription)"
                    print("Update board error: \(error)")
                }
            }
        }
    }

    // Function to delete the board
    private func deleteBoard() {
        APIService.shared.deleteBoard(boardID: boardID) { result in
            DispatchQueue.main.async {
                switch result {
                case .success:
                    onBoardChanged?() // Notify parent that a board was deleted
                    dismiss() // Dismiss the edit view
                case .failure(let error):
                    self.updateErrorMessage = "Failed to delete board: \(error.localizedDescription)"
                    print("Delete board error: \(error)")
                    // Keep the delete confirmation alert open if deletion fails
                    // No need to re-trigger $showingDeleteConfirmation as it's already true.
                    // The error message will just appear.
                }
            }
        }
    }
}

// MARK: - Preview

#Preview {
    // Provide a dummy board and boardID for previewing
    EditBoardView(board: Board(id: "1", title: "Sample Board", formattedUpdatedAt: "Yesterday"), boardID: "1") {
        print("Board changed or deleted.")
    }
}
