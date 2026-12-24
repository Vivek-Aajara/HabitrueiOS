import Combine
import Foundation
import UIKit
import GoogleSignIn
import FirebaseCore
import FirebaseAuth

enum AuthServiceError: LocalizedError {
    case googleConfiguration
    case presentationUnavailable
    case missingToken
    case notSignedIn
    case wrongCurrentPassword

    var errorDescription: String? {
        switch self {
        case .googleConfiguration:
            return "Google sign-in needs the updated Firebase configuration for this app."
        case .presentationUnavailable:
            return "Return to Habitrue and try Google sign-in again."
        case .missingToken:
            return "Google could not verify the account. Please try again."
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
    case providerDisabled = 17006
    case accountConflict = 17012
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
        let result = try await Auth.auth().signIn(withEmail: email, password: password)
        user = result.user
    }

    func signUp(email: String, password: String) async throws {
        let result = try await Auth.auth().createUser(withEmail: email, password: password)
        user = result.user
    }

    var googleOnly: Bool {
        let providers = user?.providerData.map(\.providerID) ?? []
        return providers.contains("google.com") && !providers.contains("password")
    }

    struct GoogleIdentity {
        let uid: String
        let email: String
        let firstName: String
        let lastName: String
        let isNew: Bool
    }

    func signInWithGoogle() async throws -> GoogleIdentity {
        guard let options = FirebaseApp.app()?.options,
              let clientID = options.clientID, !clientID.isEmpty,
              options.bundleID == Bundle.main.bundleIdentifier else {
            throw AuthServiceError.googleConfiguration
        }
        // The SDK raises an exception if the callback scheme is missing.
        let reversed = clientID.split(separator: ".").reversed().joined(separator: ".")
        let types = Bundle.main.object(forInfoDictionaryKey: "CFBundleURLTypes") as? [[String: Any]]
        guard types?.contains(where: {
            ($0["CFBundleURLSchemes"] as? [String])?.contains(reversed) == true
        }) == true else { throw AuthServiceError.googleConfiguration }

        guard var presenter = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: { $0.activationState == .foregroundActive && $0.keyWindow != nil })?
            .keyWindow?.rootViewController else { throw AuthServiceError.presentationUnavailable }
        while let next = presenter.presentedViewController, !next.isBeingDismissed {
            presenter = next
        }
        let google = GIDSignIn.sharedInstance
        google.configuration = GIDConfiguration(clientID: clientID)
        let result: GIDSignInResult
        do {
            result = try await google.signIn(withPresenting: presenter)
        } catch {
            // kGIDSignInErrorCodeCanceled is specific to Google's account picker.
            if (error as NSError).code == -5 { throw CancellationError() }
            throw error
        }
        guard let token = result.user.idToken?.tokenString, !token.isEmpty else {
            google.signOut()
            throw AuthServiceError.missingToken
        }
        let credential = GoogleAuthProvider.credential(
            withIDToken: token, accessToken: result.user.accessToken.tokenString
        )
        do {
            let session = try await Auth.auth().signIn(with: credential)
            user = session.user
            let profile = result.user.profile
            return GoogleIdentity(uid: session.user.uid,
                                  email: session.user.email ?? profile?.email ?? "",
                                  firstName: profile?.givenName ?? session.user.displayName ?? "",
                                  lastName: profile?.familyName ?? "",
                                  isNew: session.additionalUserInfo?.isNewUser == true)
        } catch {
            google.signOut()
            throw error
        }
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
        GIDSignIn.sharedInstance.signOut()
        user = nil
    }

    static func message(for error: Error) -> String {
        if let known = error as? AuthServiceError {
            return known.errorDescription ?? "Something went wrong. Please try again."
        }
        switch FirebaseAuthCode(error) {
        case .invalidCredential, .wrongPassword, .userNotFound:
            return "Incorrect email or password."
        case .providerDisabled:
            return "This sign-in method is disabled in Firebase Authentication."
        case .accountConflict:
            return "This email uses another sign-in method. Use your original method to continue."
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
