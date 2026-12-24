// swift-tools-version: 6.0
import Foundation
import PackageDescription

// The release workflow stamps this declaration on the tagged commit.
let binaryRelease: (version: String, checksums: [String: String])? = ("1.1.0", ["JITManager": "cd64e5d7224663c298fc70c9714559b469b99ab58f93dd8bfd938e698b2d9946", "PVJIT": "b4ce661719fd106b00f7a2549d31407548fe0358409daa0f0e0aeef7bff80a9f", "PVJITLinks": "20fa0bb54a1aca30e7cbd942191c55167416d5e92f274a12199a70c3d71fe15e"])
let environment = ProcessInfo.processInfo.environment
let buildFromSource = binaryRelease == nil || environment["PV_BUILD_FROM_SOURCE"] != nil
let buildingRelease = environment["PV_XCFRAMEWORK_BUILD"] != nil

let binaryTargets: [Target] = binaryRelease.map { release in
    release.checksums.sorted { $0.key < $1.key }.map { module, checksum in
        .binaryTarget(
            name: module,
            url: "https://github.com/Provenance-Emu/PVJIT/releases/download/\(release.version)/\(module).xcframework.zip",
            checksum: checksum
        )
    }
} ?? []

let prebuilt = (environment["PV_XCFRAMEWORK_PREBUILT"] ?? "").split(separator: " ").contains("JITManager")
let logging: Target.Dependency = .product(name: "PVLoggingCore", package: "PVLogging")
let manager: Target = prebuilt
    ? .binaryTarget(name: "JITManager", path: ".xcframework-build/JITManager.xcframework")
    : .target(
        name: "JITManager",
        dependencies: [logging, "DebuggerUtils", .product(name: "SideKit", package: "SideKit")],
        swiftSettings: [.define("_USE_ALTKIT", .when(platforms: [.iOS]))],
        linkerSettings: [.linkedFramework("Security")]
    )
let sourceTargets: [Target] = [
    manager,
    .target(name: "PVJITLinks"),
    .target(name: "DebuggerUtils", publicHeadersPath: "./"),
    .target(name: "FastmemUtil"),
    .target(
        name: "PVJIT",
        dependencies: [logging, "JITManager", "FastmemUtil"],
        resources: [.copy("PrivacyInfo.xcprivacy")],
        swiftSettings: [.define("_USE_ALTKIT", .when(platforms: [.iOS])), .define("NONJAILBROKEN")],
        linkerSettings: [.linkedFramework("UIKit", .when(platforms: [.iOS, .tvOS]))]
    )
] + (buildingRelease ? [] : [
    .testTarget(name: "PVJITLinksTests", dependencies: ["PVJITLinks"]),
    .testTarget(name: "PVJITTests", dependencies: ["PVJIT", "JITManager"])
])

// SwiftPM binary targets cannot declare their dependencies.
let managerTargets = buildFromSource ? ["JITManager"] : ["JITManager", "PVJITBinaryDependencies"]
let uiTargets = buildFromSource ? ["PVJIT"] : ["PVJIT"] + managerTargets
let package = Package(
    name: "PVJIT",
    platforms: [.iOS(.v17), .tvOS(.v17), .macOS(.v14), .macCatalyst(.v17)],
    products: [
        .library(name: "PVJITLinks", type: buildingRelease ? .dynamic : nil, targets: ["PVJITLinks"]),
        .library(name: "JITManager", type: buildingRelease && !prebuilt ? .dynamic : nil, targets: managerTargets),
        .library(name: "PVJIT", type: buildingRelease ? .dynamic : nil, targets: uiTargets)
    ] + (buildingRelease ? [] : [
        .library(name: "PVJIT-Dynamic", type: buildFromSource ? .dynamic : nil, targets: uiTargets),
        .library(name: "PVJIT-Static", type: buildFromSource ? .static : nil, targets: uiTargets)
    ]),
    dependencies: [
        .package(url: "https://github.com/Provenance-Emu/PVLogging.git", .upToNextMinor(from: "1.0.1"))
    ] + (buildFromSource && !prebuilt ? [
        .package(url: "https://github.com/SideStore/SideKit.git", exact: "0.1.0")
    ] : []),
    targets: buildFromSource ? sourceTargets : binaryTargets + [
        .target(name: "PVJITBinaryDependencies", dependencies: [logging])
    ],
    swiftLanguageModes: [.v5]
)
