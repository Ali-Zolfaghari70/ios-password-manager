import Testing
import Security
@testable import PasswortManager

struct PasswordManagerTests {
    @Test func emptyTitleIsRejected() {
        #expect(InputValidator.validate(title: "   ", username: "user", password: "secret") == .emptyTitle)
    }

    @Test func emptyUsernameIsRejected() {
        #expect(InputValidator.validate(title: "Mail", username: " ", password: "secret") == .emptyUsername)
    }

    @Test func emptyPasswordIsRejected() {
        #expect(InputValidator.validate(title: "Mail", username: "user", password: "") == .emptyPassword)
    }

    @Test func validInputIsAccepted() {
        #expect(InputValidator.validate(title: "Mail", username: "user", password: "secret") == nil)
    }

    @Test func keychainStatusMapsUserCancellation() {
        #expect(KeychainError.from(status: errSecUserCanceled) == .authenticationCancelled)
    }
}
