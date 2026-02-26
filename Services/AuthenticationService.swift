//
//  AuthenticationService.swift
//  SLPNoteApp
//
//  Handles Face ID / Touch ID authentication
//

import Foundation
import LocalAuthentication

class AuthenticationService: ObservableObject {
    @Published var isAuthenticated = false
    @Published var authenticationError: String?

    func authenticate() async -> Bool {
        let context = LAContext()
        var error: NSError?

        // Check if biometric authentication is available
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            await MainActor.run {
                self.authenticationError = error?.localizedDescription ?? "Biometric authentication not available"
                // Fall back to allowing access if biometrics not available
                self.isAuthenticated = true
            }
            return true
        }

        // Determine biometric type for messaging
        let biometricType = context.biometryType == .faceID ? "Face ID" : "Touch ID"
        let reason = "Authenticate to access SLP Notes"

        do {
            let success = try await context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason)

            await MainActor.run {
                self.isAuthenticated = success
            }

            return success
        } catch let error {
            await MainActor.run {
                self.authenticationError = error.localizedDescription
                self.isAuthenticated = false
            }

            return false
        }
    }

    func authenticateWithPasscode() async -> Bool {
        let context = LAContext()
        let reason = "Authenticate to access SLP Notes"

        do {
            let success = try await context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason)

            await MainActor.run {
                self.isAuthenticated = success
            }

            return success
        } catch {
            await MainActor.run {
                self.authenticationError = error.localizedDescription
                self.isAuthenticated = false
            }

            return false
        }
    }

    func reset() {
        isAuthenticated = false
        authenticationError = nil
    }
}
