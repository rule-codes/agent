// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "agent",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Agent", targets: ["Agent"]),
        .library(name: "Agent Context", targets: ["Agent Context"]),
        .library(name: "Agent Test Support", targets: ["Agent Test Support"]),
    ],
    traits: [
        .trait(name: "Context", description: "Agent Context: what an agent is given and when, each entry under a condition over facts")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/interface", branch: "main"),
        .package(url: "https://github.com/rule-codes/file-system", branch: "main"),
        .package(url: "https://github.com/rule-codes/kernel", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9562", branch: "main"),
        .package(url: "https://github.com/rule-codes/logic", branch: "main"),
        .package(url: "https://github.com/rule-codes/time", branch: "main"),
        .package(url: "https://github.com/rule-codes/product", branch: "main", traits: ["Macro"]),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "Agent",
            dependencies: [
                .product(name: "Byte", package: "byte"),
                .product(name: "Interface", package: "interface"),
                .product(name: "File System", package: "file-system"),
                .product(name: "Kernel", package: "kernel"),
                .product(name: "IETF RFC 9562", package: "ietf-rfc-9562"),
                .product(name: "Time", package: "time"),
                .product(name: "Product Macro", package: "product"),
            ]
        ),
        .target(
            name: "Agent Context",
            dependencies: [
                .target(name: "Agent"),
                .product(name: "Interface", package: "interface", condition: .when(traits: ["Context"])),
                .product(name: "Logic", package: "logic", condition: .when(traits: ["Context"])),
                .product(name: "Product Macro", package: "product", condition: .when(traits: ["Context"])),
                .product(name: "Time", package: "time", condition: .when(traits: ["Context"])),
            ]
        ),
        .target(
            name: "Agent Test Support",
            dependencies: [
                .target(name: "Agent"),
                .target(name: "Agent Context"),
            ]
        ),
        .testTarget(
            name: "Agent Tests",
            dependencies: [
                .target(name: "Agent"),
                .target(name: "Agent Test Support"),
                .product(name: "File System Test Support", package: "file-system"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .testTarget(
            name: "Agent Context Tests",
            dependencies: [
                .target(name: "Agent"),
                .target(name: "Agent Context"),
                .target(name: "Agent Test Support"),
                .product(name: "Logic", package: "logic", condition: .when(traits: ["Context"])),
                .product(name: "Time", package: "time", condition: .when(traits: ["Context"])),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
