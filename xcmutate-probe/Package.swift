// swift-tools-version:5.9
import PackageDescription
let package = Package(name: "Probe", targets: [.target(name: "Probe"), .testTarget(name: "ProbeTests", dependencies: ["Probe"])])
