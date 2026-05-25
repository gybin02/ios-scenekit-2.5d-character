import XCTest
@testable import Character25D

final class GameTests: XCTestCase {
    func testGameViewControllerLoads() {
        let vc = GameViewController()
        vc.loadViewIfNeeded()
        XCTAssertNotNil(vc.view)
    }
}
