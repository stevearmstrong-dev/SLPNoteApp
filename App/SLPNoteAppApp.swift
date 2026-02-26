//
//  SLPNoteAppApp.swift
//  SLPNoteApp
//
//  Main app entry point
//

import SwiftUI

@main
struct SLPNoteAppApp: App {
    let persistenceController = PersistenceController.shared
    @StateObject private var authService = AuthenticationService()
    @AppStorage("appLockEnabled") private var appLockEnabled = false

    @Environment(\.scenePhase) private var scenePhase
    @State private var showingLockScreen = false

    var body: some Scene {
        WindowGroup {
            ZStack {
                if appLockEnabled && !authService.isAuthenticated {
                    LockScreenView(authService: authService)
                } else {
                    MainTabView()
                        .environment(\.managedObjectContext, persistenceController.container.viewContext)
                }
            }
            .onChange(of: scenePhase) { oldPhase, newPhase in
                if appLockEnabled {
                    handleScenePhaseChange(newPhase)
                }
            }
            .onAppear {
                if appLockEnabled {
                    authenticateUser()
                }
            }
        }
    }

    private func handleScenePhaseChange(_ phase: ScenePhase) {
        switch phase {
        case .background:
            // App going to background - lock it
            authService.reset()
        case .active:
            // App becoming active - require authentication
            if !authService.isAuthenticated {
                authenticateUser()
            }
        case .inactive:
            break
        @unknown default:
            break
        }
    }

    private func authenticateUser() {
        Task {
            await authService.authenticate()
        }
    }
}

// MARK: - Main Tab View
struct MainTabView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Patients", systemImage: "person.3")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
        }
    }
}

// MARK: - Lock Screen View
struct LockScreenView: View {
    @ObservedObject var authService: AuthenticationService
    @State private var showingError = false

    var body: some View {
        VStack(spacing: 30) {
            Spacer()

            Image(systemName: "lock.shield.fill")
                .font(.system(size: 80))
                .foregroundColor(.blue)

            Text("SLP Notes")
                .font(.title)
                .fontWeight(.bold)

            Text("Locked")
                .font(.headline)
                .foregroundColor(.gray)

            Spacer()

            Button {
                authenticate()
            } label: {
                Label("Unlock", systemImage: "faceid")
                    .font(.headline)
                    .frame(maxWidth: 200)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }

            if let error = authService.authenticationError {
                Text(error)
                    .font(.caption)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
                    .padding()
            }

            Spacer()
        }
        .padding()
    }

    private func authenticate() {
        Task {
            let success = await authService.authenticate()
            if !success {
                // Try passcode as fallback
                await authService.authenticateWithPasscode()
            }
        }
    }
}

// MARK: - Previews
struct SLPNoteAppApp_Previews: PreviewProvider {
    static var previews: some View {
        MainTabView()
            .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
    }
}
