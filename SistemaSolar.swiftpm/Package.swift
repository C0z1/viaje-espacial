// swift-tools-version: 5.9
// Abre esta carpeta (SistemaSolar.swiftpm) con Xcode 15+ o Swift Playgrounds 4.4+ en iPad.

import PackageDescription
import AppleProductTypes

let package = Package(
    name: "SistemaSolar",
    defaultLocalization: "es",
    platforms: [
        .iOS("17.0")
    ],
    products: [
        .iOSApplication(
            name: "Viaje Espacial",
            targets: ["AppModule"],
            bundleIdentifier: "mx.c0z1.viajeespacial",
            teamIdentifier: "",
            displayVersion: "0.1",
            bundleVersion: "1",
            appIcon: .asset("AppIcon"),
            accentColor: .presetColor(.orange),
            supportedDeviceFamilies: [
                .pad,
                .phone
            ],
            supportedInterfaceOrientations: [
                .landscapeRight,
                .landscapeLeft,
                .portrait
            ]
        )
    ],
    targets: [
        .executableTarget(
            name: "AppModule",
            path: ".",
            resources: [
                .process("Resources")
            ]
        )
    ]
)
