import XCTest
@testable import MBQuickDemoiOSClient

final class MBQuickDemoiOSClientTests: XCTestCase {
    /// Proof-of-life: the test target compiles + links against the app
    /// module, and the screen the app actually launches into can be
    /// constructed. (It used to construct the bootstrap `ContentView`,
    /// which this story deleted — `LoginView` is the root now.) Behaviour
    /// lives in `LoginViewModelTests` / `LoginViewTests`.
    @MainActor
    func test_rootScreen_initializes() {
        _ = LoginView()
    }
}
