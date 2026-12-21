import Testing
@testable import Probe
@Test func swiftTestingPass() { #expect(1 == 1) }
@Test func swiftTestingFail() { if mode().contains("sfail") { #expect(1 == 2) } }
