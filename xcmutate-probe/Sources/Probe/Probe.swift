import Foundation
public func mode() -> String { ProcessInfo.processInfo.environment["PROBE"] ?? "" }
