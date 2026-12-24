import Combine
import Foundation

@MainActor
final class AuthViewModel: ObservableObject {

    @Published var loginEmail = ""
    @Published var loginPassword = ""
    @Published var isLoginPasswordRevealed = false

    @Published var firstName = ""
    @Published var lastName = ""
    @Published var signUpEmail = ""
    @Published var signUpPassword = ""
    @Published var isSignUpPasswordRevealed = false

    @Published var isLoading = false
    @Published private(set) var isGoogleLoading = false
    @Published private(set) var googleError: String?
    @Published var errorMessage: String?
    @Published var infoMessage: String?

    // Computed, not stored, so previews that never touch Firebase don't crash.
    private var auth: AuthService { AuthService.shared }
    private var sync: SyncService { SyncService.shared }
    private var profile: UserProfileStore { UserProfileStore.shared }

    var isLoginValid: Bool {
        loginEmail.contains("@") && loginPassword.count >= 6
    }

    var isSignUpValid: Bool {
        !firstName.isEmpty && !lastName.isEmpty
            && signUpEmail.contains("@") && signUpPassword.count >= 6
    }

    func loginWithGoogle(onSuccess: @escaping () -> Void) {
        guard !isLoading else { return }
        errorMessage = nil
        infoMessage = nil
        googleError = nil
        isLoading = true
        isGoogleLoading = true
        Task {
            defer {
                isGoogleLoading = false
                isLoading = false
            }
            do {
                let identity = try await auth.signInWithGoogle()
                await sync.startSession(uid: identity.uid)
                guard auth.uid == identity.uid else { return }
                if profile.firstName.isEmpty && profile.lastName.isEmpty {
                    profile.firstName = identity.firstName
                    profile.lastName = identity.lastName
                }
                if profile.email.isEmpty { profile.email = identity.email }
                if identity.isNew { sync.pushProfile(profile) }
                loginPassword = ""
                signUpPassword = ""
                onSuccess()
            } catch is CancellationError {
                // The user can immediately choose a different sign-in method.
            } catch {
                let code = (error as NSError).code
                if code == 17004 || code == 17009 || code == 17011 {
                    googleError = "Firebase could not verify your Google sign-in. Try again."
                } else {
                    googleError = AuthService.message(for: error)
                }
            }
        }
    }

    func login(onSuccess: @escaping () -> Void) {
        guard !isLoading else { return }
        googleError = nil
        guard isLoginValid else {
            errorMessage = "Enter a valid email and a password of 6+ characters."
            return
        }
        errorMessage = nil
        infoMessage = nil
        isLoading = true
        let email = loginEmail.trimmingCharacters(in: .whitespacesAndNewlines)

        Task {
            defer { isLoading = false }
            do {
                try await auth.signIn(email: email, password: loginPassword)
                if let uid = auth.uid {
                    await sync.startSession(uid: uid)
                }
                profile.email = auth.email ?? email
                loginPassword = ""
                onSuccess()
            } catch {
                errorMessage = AuthService.message(for: error)
            }
        }
    }

    func register(onSuccess: @escaping () -> Void) {
        guard !isLoading else { return }
        googleError = nil
        guard isSignUpValid else {
            errorMessage = "Fill every field with a valid email and 6+ char password."
            return
        }
        errorMessage = nil
        infoMessage = nil
        isLoading = true
        let email = signUpEmail.trimmingCharacters(in: .whitespacesAndNewlines)
        let first = firstName.trimmingCharacters(in: .whitespacesAndNewlines)
        let last = lastName.trimmingCharacters(in: .whitespacesAndNewlines)

        Task {
            defer { isLoading = false }
            do {
                try await auth.signUp(email: email, password: signUpPassword)
                guard let uid = auth.uid else { return }
                await sync.startSession(uid: uid)

                profile.firstName = first
                profile.lastName = last
                profile.email = email
                sync.pushProfile(profile)

                signUpPassword = ""
                onSuccess()
            } catch {
                errorMessage = AuthService.message(for: error)
            }
        }
    }

    func sendPasswordReset() {
        guard !isLoading else { return }
        googleError = nil
        let email = loginEmail.trimmingCharacters(in: .whitespacesAndNewlines)
        guard email.contains("@") else {
            infoMessage = nil
            errorMessage = "Enter your email above first."
            return
        }
        errorMessage = nil
        isLoading = true
        Task {
            defer { isLoading = false }
            do {
                try await auth.sendPasswordReset(email: email)
                infoMessage = "If an account exists for \(email), a reset link is on its way."
            } catch {
                errorMessage = AuthService.message(for: error)
            }
        }
    }
}
