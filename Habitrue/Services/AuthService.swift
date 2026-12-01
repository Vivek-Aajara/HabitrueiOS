import FirebaseCore
import FirebaseAuth

enum AuthServiceError: LocalizedError {
    case notSignedIn
    case wrongCurrentPassword

    var errorDescription: String? {
        switch self {
        case .notSignedIn: return "You're signed out. Please log in again."
        case .wrongCurrentPassword: return "Your current password is incorrect."
        }
    }
}

// Firebase Auth's stable numeric error codes. Matching on these avoids depending on
// whether the SDK exposes AuthErrorCode as an enum or a struct (it changed between versions).
private enum FirebaseAuthCode: Int {
    case invalidCredential = 17004
    case userDisabled = 17005
    case emailAlreadyInUse = 17007
    case invalidEmail = 17008
    case wrongPassword = 17009
    case tooManyRequests = 17010
    case userNotFound = 17011
    case requiresRecentLogin = 17014
    case networkError = 17020
    case weakPassword = 17026

    init?(_ error: Error) {
        self.init(rawValue: (error as NSError).code)
    }
}

@MainActor
final class AuthService: ObservableObject {
    static let shared = AuthService()

    @Published private(set) var user: User?
    private var listener: AuthStateDidChangeListenerHandle?

    // The guard keeps Xcode previews from crashing (Firebase isn't configured there).
    private init() {
        guard FirebaseApp.app() != nil else { return }
        user = Auth.auth().currentUser
        listener = Auth.auth().addStateDidChangeListener { [weak self] _, _ in
            Task { @MainActor in
                self?.user = Auth.auth().currentUser
            }
        }
    }

    var isSignedIn: Bool { user != nil }
    var uid: String? { user?.uid }
    var email: String? { user?.email }

    func signIn(email: String, password: String) async throws {
        _ = try await Auth.auth().signIn(withEmail: email, password: password)
    }

    func signUp(email: String, password: String) async throws {
        _ = try await Auth.auth().createUser(withEmail: email, password: password)
    }

    func sendPasswordReset(email: String) async throws {
        try await Auth.auth().sendPasswordReset(withEmail: email)
    }

    // Changing a password needs a fresh login: reauthenticate first, then update.
    func changePassword(current: String, new: String) async throws {
        guard let user = Auth.auth().currentUser, let email = user.email else {
            throw AuthServiceError.notSignedIn
        }
        let credential = EmailAuthProvider.credential(withEmail: email, password: current)
        do {
            _ = try await user.reauthenticate(with: credential)
        } catch {
            let code = FirebaseAuthCode(error)
            if code == .invalidCredential || code == .wrongPassword {
                throw AuthServiceError.wrongCurrentPassword
            }
            throw error
        }
        try await user.updatePassword(to: new)
    }

    func signOut() throws {
        try Auth.auth().signOut()
    }

    static func message(for error: Error) -> String {
        if let known = error as? AuthServiceError {
            return known.errorDescription ?? "Something went wrong. Please try again."
        }
        switch FirebaseAuthCode(error) {
        case .invalidCredential, .wrongPassword, .userNotFound:
            return "Incorrect email or password."
        case .emailAlreadyInUse:
            return "An account with this email already exists. Try logging in."
        case .weakPassword:
            return "Choose a stronger password (6+ characters)."
        case .invalidEmail:
            return "That email address doesn't look right."
        case .networkError:
            return "No connection. Check your internet and try again."
        case .tooManyRequests:
            return "Too many attempts. Wait a moment and try again."
        case .userDisabled:
            return "This account has been disabled."
        case .requiresRecentLogin:
            return "Please log in again to do this."
        case .none:
            return "Something went wrong. Please try again."
        }
    }
}
