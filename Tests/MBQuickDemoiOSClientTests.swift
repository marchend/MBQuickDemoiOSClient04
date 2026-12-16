import XCTest
@testable import MBQuickDemoiOSClient

final class MBQuickDemoiOSClientTests: XCTestCase {
    /// Bootstrap proof-of-life: test target compiles + links against the
    /// app module. Real behavior tests (Login, Landing, networking)
    /// belong in feature stories.
    func test_contentView_initializes() {
        _ = ContentView()
    }
}
