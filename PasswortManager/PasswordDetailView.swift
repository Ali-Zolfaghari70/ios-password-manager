import SwiftUI

struct PasswordDetailView: View {
    @Bindable var viewModel: PasswordListViewModel
    let entry: PasswordEntry

    var body: some View {
        Form {
            Section("Eintrag") {
                LabeledContent("Titel", value: entry.title)
                LabeledContent("Benutzername", value: entry.username)
            }

            Section("Passwort") {
                if viewModel.selectedEntry?.id == entry.id, let password = viewModel.revealedPassword {
                    Text(password)
                        .textSelection(.enabled)
                        .accessibilityIdentifier("revealedPassword")
                } else {
                    Text("••••••••")
                        .foregroundStyle(.secondary)
                    Button("Mit Face ID anzeigen") {
                        viewModel.open(entry)
                    }
                }
            }

            if viewModel.selectedEntry?.id == entry.id, viewModel.revealedPassword != nil {
                Section {
                    Button("Eintrag löschen", role: .destructive) {
                        viewModel.deleteSelected()
                    }
                }
            }
        }
        .navigationTitle(entry.title)
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear { viewModel.closePassword() }
    }
}
