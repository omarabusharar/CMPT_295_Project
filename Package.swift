// swift-tools-version: 5.7.1
import PackageDescription

let package = Package(
    name: "matrix_multiplication",
    platforms: [.macOS(.v12)],
    targets: [
         .target(
            name: "C_ASM",
            cSettings: [
                .unsafeFlags(["-O3", "-march=haswell", "-Wall", "-Wpedantic"])
            ]
        ),
        .executableTarget(
            name: "matrix_multiplication",
            dependencies: ["C_ASM"],
            path: "./Sources/Swift"
        )   
    ]
)