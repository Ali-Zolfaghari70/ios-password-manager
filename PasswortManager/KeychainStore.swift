import Foundation
import Security
import LocalAuthentication

enum KeychainError: Error, Equatable {
    case status(OSStatus)
    case invalidData
    case accessControlCreation
    case authenticationCancelled
    case authenticationFailed
    case itemUnavailable
    case biometricSetChanged

    var germanMessage: String {
        switch self {
        case .status(let code):
            let description = SecCopyErrorMessageString(code, nil) as String? ?? "Unbekannter Keychain-Fehler"
            return "\(description) (\(code))"
        case .invalidData:
            return "Die gespeicherten Daten sind ungültig."
        case .accessControlCreation:
            return "Die Face-ID-Schutzregel konnte nicht erstellt werden."
        case .authenticationCancelled:
            return "Face ID wurde abgebrochen. Das Passwort bleibt verborgen."
        case .authenticationFailed:
            return "Face ID konnte nicht bestätigen. Bitte erneut versuchen."
        case .itemUnavailable, .biometricSetChanged:
            return "Der Eintrag ist nicht mehr lesbar. Face ID wurde möglicherweise neu eingerichtet. Bitte lege den Eintrag neu an."
        }
    }

    static func from(status: OSStatus) -> KeychainError {
        switch status {
        case errSecUserCanceled: .authenticationCancelled
        case errSecAuthFailed: .authenticationFailed
        case errSecItemNotFound: .itemUnavailable
        default: .status(status)
        }
    }
}

actor KeychainStore {
    private let metadataService = "at.fhjoanneum.passwordmanager.metadata"
    private let passwordService = "at.fhjoanneum.passwordmanager.password"

    private func query(service: String, account: String) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
    }

    private func makeAccessControl() throws -> SecAccessControl {
        var error: Unmanaged<CFError>?
        guard let control = SecAccessControlCreateWithFlags(
            nil,
            kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly,
            .biometryCurrentSet,
            &error
        ) else {
            throw KeychainError.accessControlCreation
        }
        return control
    }

    private func saveMetadata(_ entry: PasswordEntry) throws {
        let data = try JSONEncoder().encode(entry)
        let base = query(service: metadataService, account: entry.id)
        let add: [String: Any] = base.merging([
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]) { _, new in new }

        let status = SecItemAdd(add as CFDictionary, nil)
        if status == errSecDuplicateItem {
            let updateStatus = SecItemUpdate(base as CFDictionary, [kSecValueData as String: data] as CFDictionary)
            guard updateStatus == errSecSuccess else { throw KeychainError.from(status: updateStatus) }
        } else if status != errSecSuccess {
            throw KeychainError.from(status: status)
        }
    }

    func save(_ entry: PasswordEntry, password: String) throws {
        // Create the protected password item first. Metadata is added only after this succeeds.
        let accountQuery = query(service: passwordService, account: entry.id)
        var passwordItem = accountQuery
        passwordItem[kSecValueData as String] = Data(password.utf8)
        passwordItem[kSecAttrAccessControl as String] = try makeAccessControl()

        let passwordStatus = SecItemAdd(passwordItem as CFDictionary, nil)
        guard passwordStatus == errSecSuccess else {
            throw KeychainError.from(status: passwordStatus)
        }

        do {
            try saveMetadata(entry)
        } catch {
            SecItemDelete(accountQuery as CFDictionary)
            throw error
        }
    }

    func list() throws -> [PasswordEntry] {
        let request: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: metadataService,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitAll
        ]

        var result: CFTypeRef?
        let status = SecItemCopyMatching(request as CFDictionary, &result)
        if status == errSecItemNotFound { return [] }
        guard status == errSecSuccess else { throw KeychainError.from(status: status) }
        guard let rows = result as? [Data] else { throw KeychainError.invalidData }

        return try rows.map { data in
            do { return try JSONDecoder().decode(PasswordEntry.self, from: data) }
            catch { throw KeychainError.invalidData }
        }.sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }

    func loadPassword(id: String, reason: String) async throws -> String {
        let context = LAContext()
        context.localizedReason = reason

        #if targetEnvironment(simulator)
        // The simulator does not enforce the Keychain biometric access-control rule.
        // This extra check is simulator-only; the Keychain item remains protected by .biometryCurrentSet.
        var policyError: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &policyError) else {
            throw KeychainError.authenticationFailed
        }
        do {
            let accepted = try await context.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: reason
            )
            guard accepted else { throw KeychainError.authenticationFailed }
        } catch let error as LAError {
            if error.code == .userCancel || error.code == .appCancel || error.code == .systemCancel {
                throw KeychainError.authenticationCancelled
            }
            throw KeychainError.authenticationFailed
        }
        #endif

        var request = query(service: passwordService, account: id)
        request[kSecReturnData as String] = true
        request[kSecMatchLimit as String] = kSecMatchLimitOne
        request[kSecUseAuthenticationContext as String] = context

        var result: CFTypeRef?
        let status = SecItemCopyMatching(request as CFDictionary, &result)
        guard status == errSecSuccess else { throw KeychainError.from(status: status) }
        guard let data = result as? Data, let password = String(data: data, encoding: .utf8) else {
            throw KeychainError.invalidData
        }
        return password
    }

    func delete(id: String) throws {
        let passwordQuery = query(service: passwordService, account: id)
        let passwordStatus = SecItemDelete(passwordQuery as CFDictionary)
        guard passwordStatus == errSecSuccess || passwordStatus == errSecItemNotFound else {
            throw KeychainError.from(status: passwordStatus)
        }

        let metadataQuery = query(service: metadataService, account: id)
        let metadataStatus = SecItemDelete(metadataQuery as CFDictionary)
        guard metadataStatus == errSecSuccess || metadataStatus == errSecItemNotFound else {
            throw KeychainError.from(status: metadataStatus)
        }
    }
}
