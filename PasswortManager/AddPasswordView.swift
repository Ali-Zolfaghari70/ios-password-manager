import SwiftUI

struct AddPasswordView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: PasswordListViewModel
    @State private var title = ""
    @State private var username = ""
    @State private var password = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Eintragsdaten") {
                    TextField("Titel", text: $title)
                        .textInputAutocapitalization(.words)
                    TextField("Benutzername", text: $username)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    SecureField("Passwort", text: $password)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
                Section {
                    Text("Das Passwort wird geschützt in der iOS-Keychain gespeichert. Beim Speichern ist keine Face-ID-Abfrage erforderlich.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Neuer Eintrag")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Speichern") {
                        viewModel.add(title: title, username: username, password: password)
                        if viewModel.errorMessage == nil { dismiss() }
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
                              username.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
                              password.isEmpty)
                }
            }
        }
    }
}
