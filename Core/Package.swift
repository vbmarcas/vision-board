// swift-tools-version:6.0
// Regras do Lumea: só Foundation, compila e é testado no Windows (decisão 6).
import PackageDescription

let package = Package(
    name: "LumeaCore",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
    ],
    products: [
        .library(name: "LumeaCore", targets: ["LumeaCore"]),
    ],
    targets: [
        .target(name: "LumeaCore"),
        .testTarget(name: "LumeaCoreTests", dependencies: ["LumeaCore"]),
    ]
)
