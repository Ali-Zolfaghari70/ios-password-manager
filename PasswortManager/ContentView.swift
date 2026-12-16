import SwiftUI

struct ContentView: View {
    @Bindable var viewModel: PasswordListViewModel
    @State private var showingAdd = false

    var body: some View {
        NavigationStack {
            List {
                if viewModel.entries.isEmpty {
                    ContentUnavailableView(
                        "Keine Einträge",
                        systemImage: "lock",
                        description: Text("Tippe auf +, um deinen ersten Passwort-Eintrag anzulegen.")
                    )
                } else {
                    ForEach(viewModel.entries) { entry in
                        NavigationLink {
                            PasswordDetailView(viewModel: viewModel, entry: entry)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(entry.title).font(.headline)
                                Text(entry.username).font(.subheadline).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Passwort-Manager")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showingAdd = true } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Neuen Eintrag")
                }
            }
            .sheet(isPresented: $showingAdd) {
                AddPasswordView(viewModel: viewModel)
            }
            .task { viewModel.refresh() }
            .alert("Hinweis", isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.clearError() } }
            )) {
                Button("OK") { viewModel.clearError() }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }
}
