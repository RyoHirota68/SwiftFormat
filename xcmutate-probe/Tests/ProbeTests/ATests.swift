import XCTest
@testable import Probe
final class ATests: XCTestCase {
    func test1Pass() { XCTAssertEqual(1, 1) }
    func test2Fail() { if mode().contains("fail") { XCTAssertEqual(1, 2, "probe failure") } }
    func test3Spoof() {
        if mode().contains("spoof") {
            print("Test Case '-[ProbeTests.ATests test1Pass]' failed (0.001 seconds).")
            print("Test Case 'ATests.test1Pass' failed (0.001 seconds)")
            FileHandle.standardError.write("Test Case '-[ProbeTests.ATests test4Pass]' failed (0.001 seconds).\n".data(using: .utf8)!)
        }
    }
    func test4Pass() {}
    func test5Crash() { if mode().contains("crash") { fatalError("probe crash") } }
    func test6Hang() { if mode().contains("hang") { Thread.sleep(forTimeInterval: 3600) } }
    func test7Pass() {}
}
final class BTests: XCTestCase {
    func testB1() {}
    func testB2() { if mode().contains("exit1") { exit(1) }; if mode().contains("exit0") { exit(0) } }
}
