// swift-tools-version:5.10
// The native macOS shell of Synapse Setup. The work happens in the Rust core, reached through the
// bundled `synapse-setup-bridge` helper (JSON lines over a pipe); this package is only the UI.
import PackageDescription

let package = Package(
    name: "SynapseSetup",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "SynapseSetup",
            path: "Sources/SynapseSetup"
        ),
    ]
)
