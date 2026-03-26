// KanbanBoardView.swift

import SwiftUI
import Observation

struct KanbanBoardView: View {
    let boardID: String
    let title: String
    
    @State private var columns: [Column] = []
    @State private var isLoading = false
    @State private var errorMessage: String? = nil
    @State private var showingCreateColumnSheet = false

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(alignment: .top, spacing: 16) {
                ForEach(columns.sorted(by: { $0.position < $1.position })) { column in
                    ColumnView(column: column, boardID: boardID) { updatedColumn in
                        // Find and update the column in the state array
                        if let index = columns.firstIndex(where: { $0.id == updatedColumn.id }) {
                            columns[index] = updatedColumn
                        }
                    }
                }
                
                // Button to add new column
                Button {
                    showingCreateColumnSheet = true
                } label: {
                    Label("Add Column", systemImage: "plus.circle.fill")
                        .padding()
                        .frame(width: 280, alignment: .leading)
                        .background(Color(uiColor: .systemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .shadow(color: .black.opacity(0.05), radius: 2, y: 1)
                        .tint(.secondary)
                }
            }
            .padding()
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .overlay {
            if isLoading && columns.isEmpty {
                ProgressView()
            } else if !isLoading && columns.isEmpty && errorMessage == nil {
                // Replaced ContentUnavailableView with a custom equivalent for iOS 15.6
                VStack {
                    Image(systemName: "rectangle.portrait.on.rectangle.portrait.fill")
                        .font(.largeTitle)
                        .padding(.bottom, 5)
                    Text("No Columns")
                        .font(.title2)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .foregroundStyle(.secondary)
            } else if let errorMessage {
                // Replaced ContentUnavailableView with a custom equivalent for iOS 15.6
                VStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.largeTitle)
                        .padding(.bottom, 5)
                    Text(errorMessage)
                        .font(.title2)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .foregroundStyle(.secondary)
            }
        }
        .task { await loadBoardDetail() }
        .refreshable { await loadBoardDetail() }
        .sheet(isPresented: $showingCreateColumnSheet) {
            CreateColumnView(boardID: boardID) { newColumn in
                // Add the new column to the list immediately
                columns.append(newColumn)
                columns.sort { $0.position < $1.position } // Keep sorted
            }
        }
    }

    func loadBoardDetail() async {
        isLoading = true; errorMessage = nil
        do {
            let detail = try await APIService.shared.fetchBoardDetail(id: boardID)
            columns = detail.columns
        } catch {
            print("KanbanBoardView Error: \(error)")
            errorMessage = "Failed to load board details."
        }
        isLoading = false
    }
}


// Helper View for a single Column
struct ColumnView: View {
    @State var column: Column // Use @State to allow internal modifications
    let boardID: String
    var onColumnUpdate: ((Column) -> Void)? // Callback for when column is updated
    @State private var showingCreateCardSheet = false
    @State private var showingEditColumnSheet = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(column.title)
                    .font(.headline)
                    .foregroundStyle(.secondary)
                Spacer()
                
                Button { showingEditColumnSheet = true } label: { Image(systemName: "pencil") }
                    .buttonStyle(.plain).tint(.secondary)

                Button { showingCreateCardSheet = true } label: { Image(systemName: "plus.circle") }
                    .buttonStyle(.plain).tint(.secondary)
            }
            .padding(.horizontal)
            
            ScrollView {
                LazyVStack(spacing: 12) {
                    // Now this assignment should work because column.cards is a var
                    ForEach(column.cards?.sorted(by: { $0.position < $1.position }) ?? []) { card in
                        CardView(card: card, columnID: column.id, boardID: boardID) { updatedCard in
                            // Find the index of the card in the column's cards array and update it
                            if let index = column.cards?.firstIndex(where: { $0.id == updatedCard.id }) {
                                column.cards?[index] = updatedCard // This assignment now works
                                column.cards?.sort { $0.position < $1.position } // Ensure sorted by position
                                onColumnUpdate?(column) // Notify parent that the column's data changed
                            }
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
        .frame(width: 280)
        .padding(.vertical)
        .background(Color(uiColor: .secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 2, y: 1)
        .sheet(isPresented: $showingCreateCardSheet) {
            CreateCardView(columnID: column.id, boardID: boardID) { newCard in
                // Add the new card to the column's cards array
                // This assignment now works because column.cards is a var
                if column.cards == nil {
                    column.cards = [newCard]
                } else {
                    column.cards?.append(newCard)
                }
                column.cards?.sort { $0.position < $1.position } // Ensure sorted by position
                onColumnUpdate?(column) // Notify parent of column update
            }
        }
        .sheet(isPresented: $showingEditColumnSheet) {
            EditColumnView(column: column) { updatedColumn in
                self.column = updatedColumn // Update the local state
                onColumnUpdate?(updatedColumn) // Notify parent of column update
            }
        }
    }
}

// Helper View for a single Card
struct CardView: View {
    @State var card: Card // Use @State to allow local modifications and passing to edit view
    let columnID: String // Needed to pass to EditCardView
    let boardID: String // Needed to pass to EditCardView
    var onCardUpdate: ((Card) -> Void)? // Callback for when card is updated

    @State private var showingEditCardSheet = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(card.title).font(.headline) // Works because Card.title is now var
            if !card.description.isEmpty {
                Text(card.description).font(.subheadline).foregroundStyle(.secondary).lineLimit(3) // Works because Card.description is now var
            }
            // You could add priority, labels, etc. here
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white) // Cards usually have a white background
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .shadow(color: .black.opacity(0.05), radius: 2, y: 1)
        .onTapGesture {
            showingEditCardSheet = true // Show the edit sheet when tapped
        }
        .sheet(isPresented: $showingEditCardSheet) {
            EditCardView(card: card, columnID: columnID, boardID: boardID) { updatedCard in
                self.card = updatedCard // Update the local state
                onCardUpdate?(updatedCard) // Notify parent of card update
            }
        }
    }
}
