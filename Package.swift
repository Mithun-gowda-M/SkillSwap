// swift-tools-version: 6.0

import PackageDescription
import AppleProductTypes

let package = Package(
    name: "SkillSwap",
    platforms: [
        .iOS("17.0")
    ],
    products: [
        .iOSApplication(
            name: "SkillSwap",
            targets: ["AppModule"],
            bundleIdentifier: "com.studentchallenge.SkillSwap",
            teamIdentifier: "",
            displayVersion: "1.0",
            bundleVersion: "1",
            appIcon: .placeholder(icon: .twoPeople),
            accentColor: .presetColor(.indigo),
            supportedDeviceFamilies: [
                .pad,
                .phone
            ],
            supportedInterfaceOrientations: [
                .portrait,
                .landscapeRight,
                .landscapeLeft,
                .portraitUpsideDown(.when(deviceFamilies: [.pad]))
            ],
            appCategory: .education
        )
    ],
    targets: [
        .executableTarget(
            name: "AppModule",
            path: "Sources"
        )
    ]
)
