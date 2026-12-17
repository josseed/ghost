// swift-tools-version:5.9
//
// Ghost se compila solo con las Command Line Tools de Xcode:
//   swift build -c release
// El bundle Ghost.app lo arma ./install.sh (Info.plist, icono, CLI, Sparkle y firma ad-hoc).

import PackageDescription

let package = Package(
    name: "Ghost",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "Ghost", targets: ["Ghost"])
    ],
    dependencies: [
        // Actualizaciones dentro de la app. Versión exacta; Package.resolved fija la revisión.
        .package(url: "https://github.com/sparkle-project/Sparkle", exact: "2.10.1")
    ],
    targets: [
        .target(name: "GhostSecurity"),
        .executableTarget(name: "GhostLidService", dependencies: ["GhostSecurity"]),
        .testTarget(name: "GhostSecurityTests", dependencies: ["GhostSecurity"]),
        .executableTarget(
            name: "Ghost",
            dependencies: ["GhostSecurity", .product(name: "Sparkle", package: "Sparkle")],
            path: "Sources/Ghost",
            // SwiftPM no admite Info.plist como recurso: install.sh lo copia a Ghost.app/Contents.
            exclude: ["Resources/Info.plist"],
            linkerSettings: [
                // Sparkle.framework vive en Ghost.app/Contents/Frameworks.
                .unsafeFlags(["-Xlinker", "-rpath", "-Xlinker", "@executable_path/../Frameworks"]),
                .linkedFramework("AppKit"),
                .linkedFramework("Carbon"),
                .linkedFramework("IOKit"),
                .linkedFramework("ServiceManagement")
            ]
        )
    ]
)
