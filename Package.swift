// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MermaidStudio",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "MermaidStudio", targets: ["MermaidStudio"])
    ],
    targets: [
        .executableTarget(
            name: "MermaidStudio",
            path: "Sources/MermaidStudio",
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("WebKit"),
                .linkedFramework("ImageIO"),
                .linkedFramework("UniformTypeIdentifiers")
            ]
        )
    ]
)
