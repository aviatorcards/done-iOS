//
//  DashboardView.swift
//  Done
//

import SwiftUI

struct DashboardView: View {
    @State private var boards: [Board] = []
    @State private var isLoading = false
    @State private var errorMessage: String? = nil
    @State private var showingCreateBoardSheet: Bool = false // New state for presenting the sheet

    var body: some View {
        List(boards) { board in
            NavigationLink(destination: KanbanBoardView(boardID: board.id, title: board.title)) {
                VStack(alignment: .leading) {
                    Text(board.title).font(.headline)
                    if let date = board.formattedUpdatedAt {
                        Text("Updated \(date)").font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
        }
        .navigationTitle("done.")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showingCreateBoardSheet = true
                } label: {
                    Label("Add Board", systemImage: "plus.circle.fill")
                }
            }
        }
        .sheet(isPresented: $showingCreateBoardSheet) {
            CreateBoardView { newBoard in
                // Append the new board to the list immediately
                boards.append(newBoard)
            }
        }
        .overlay {
            if isLoading && boards.isEmpty {
                ProgressView()
            } else if !isLoading && boards.isEmpty && errorMessage == nil {
                // Only show "No Boards" if not loading and no specific error
                ContentUnavailableView("No Boards", systemImage: "list.bullet.rectangle.portrait")
            } else if let errorMessage {
                ContentUnavailableView(errorMessage, systemImage: "exclamationmark.triangle.fill")
            }
        }
        .task { await loadBoards() }
        .refreshable { await loadBoards() }
    }

    func loadBoards() async {
        isLoading = true; errorMessage = nil
        do {
            boards = try await APIService.shared.fetchBoards()
        } catch {
            print("Dashboard Error: \(error)")
            errorMessage = "Failed to load boards."
        }
        isLoading = false
    }
}
