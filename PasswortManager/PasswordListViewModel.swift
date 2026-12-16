import Foundation
import Observation

@MainActor
@Observable
final class PasswordListViewModel {
    private let store = KeychainStore()

    private(set) var entries: [PasswordEntry] = []
    private(set) var revealedPassword: String?
    private(set) var selectedEntry: PasswordEntry?
    private(set) var errorMessage: String?
    private(set) var isLoading = false

    func refresh() {
        isLoading = true
        Task {
            defer { isLoading = false }
            do {
                entries = try await store.list()
            } catch {
                show(error)
            }
        }
    }

    func add(title: String, username: String, password: String) {
        if let validation = InputValidator.validate(title: title, username: username, password: password) {
            errorMessage = validation.message
            return
        }

        let entry = PasswordEntry(
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            username: username.trimmingCharacters(in: .whitespacesAndNewlines)
        )

        Task {
            do {
                try await store.save(entry, password: password)
                refresh()
            } catch {
                show(error)
            }
        }
    }

    func open(_ entry: PasswordEntry) {
        selectedEntry = entry
        revealedPassword = nil
        Task {
            do {
                revealedPassword = try await store.loadPassword(
                    id: entry.id,
                    reason: "Bitte bestätige deine Identität, um das Passwort für \(entry.title) zu öffnen."
                )
            } catch {
                show(error)
            }
        }
    }

    func closePassword() {
        revealedPassword = nil
        selectedEntry = nil
    }

    func deleteSelected() {
        guard let entry = selectedEntry else { return }
        Task {
            do {
                try await store.delete(id: entry.id)
                closePassword()
                refresh()
            } catch {
                show(error)
            }
        }
    }

    func clearError() { errorMessage = nil }

    private func show(_ error: Error) {
        if let keychainError = error as? KeychainError {
            errorMessage = keychainError.germanMessage
        } else {
            errorMessage = error.localizedDescription
        }
    }
}
