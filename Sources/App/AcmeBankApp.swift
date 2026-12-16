import SwiftUI

/// Entry point. The real app will swap between Login and Landing screens
/// here (see docs/bootstrap.md) — those screens are future work; this PR
/// only ships the scaffold (XcodeGen project, base-URL config, palette
/// tokens) and a placeholder root view that proves the toolchain works
/// end to end.
@main
struct AcmeBankApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
