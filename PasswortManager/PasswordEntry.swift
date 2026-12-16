import Foundation

struct PasswordEntry: Identifiable, Codable, Hashable, Sendable {
    let id: String
    var title: String
    var username: String

    init(id: String = UUID().uuidString, title: String, username: String) {
        self.id = id
        self.title = title
        self.username = username
    }
}

enum InputValidationError: Error, Equatable {
    case emptyTitle
    case emptyUsername
    case emptyPassword

    var message: String {
        switch self {
        case .emptyTitle: "Bitte einen Titel eingeben."
        case .emptyUsername: "Bitte einen Benutzernamen eingeben."
        case .emptyPassword: "Bitte ein Passwort eingeben."
        }
    }
}

enum InputValidator {
    static func validate(title: String, username: String, password: String) -> InputValidationError? {
        if title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return .emptyTitle }
        if username.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return .emptyUsername }
        if password.isEmpty { return .emptyPassword }
        return nil
    }
}
