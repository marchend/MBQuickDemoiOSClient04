import SwiftUI

/// Entry point.
///
/// The app launches straight into `LoginView` — the first screen the
/// customer (and the steering committee) sees. The Hello-World
/// `ContentView` the bootstrap PR shipped has been deleted rather than
/// left beside it: two roots would mean the placeholder stayed the live
/// one.
///
/// Swapping Login <-> Landing once sign-in succeeds is MBQDM04-9/-10's
/// work; there is no navigation here yet, by design.
@main
struct AcmeBankApp: App {
    var body: some Scene {
        WindowGroup {
            LoginView()
        }
    }
}
