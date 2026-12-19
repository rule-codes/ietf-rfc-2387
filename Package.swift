// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "ietf-rfc-2387",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "IETF RFC 2387",
            targets: ["IETF RFC 2387"]
        ),
        .library(
            name: "IETF RFC 2387 Foundation Integration",
            targets: ["IETF RFC 2387 Foundation Integration"]
        ),
        .library(
            name: "IETF RFC 2387 Coder",
            targets: ["IETF RFC 2387 Coder"]
        ),
    ],
    traits: [
        .trait(name: "Coder", description: "Coder integration for multipart/related bodies")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ietf-rfc", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-2045", branch: "main", traits: [.trait(name: "Coder", condition: .when(traits: ["Coder"]))]),
        .package(url: "https://github.com/rule-codes/ietf-rfc-2046", branch: "main", traits: [.trait(name: "Coder", condition: .when(traits: ["Coder"]))]),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5322", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-6838", branch: "main"),
        .package(url: "https://github.com/rule-codes/coder", branch: "main"),
        .package(url: "https://github.com/rule-codes/cursor", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/parser",
            branch: "main",
            traits: [
                .trait(name: "Append", condition: .when(traits: ["Coder"])), .trait(name: "Either", condition: .when(traits: ["Coder"])), .trait(name: "Iterator", condition: .when(traits: ["Coder"])),
                .trait(name: "IteratorLeaves", condition: .when(traits: ["Coder"])), .trait(name: "Map", condition: .when(traits: ["Coder"])),
                .trait(name: "Product", condition: .when(traits: ["Coder"])), .trait(name: "Skip", condition: .when(traits: ["Coder"])),
            ]
        ),
        .package(url: "https://github.com/rule-codes/serializer", branch: "main"),
        .package(url: "https://github.com/rule-codes/binary", branch: "main", traits: [.trait(name: "Serializer", condition: .when(traits: ["Coder"]))]),
    ],
    targets: [
        .target(
            name: "IETF RFC 2387",
            dependencies: [
                .product(name: "IETF RFC", package: "ietf-rfc"),
                .product(name: "Byte", package: "byte"),
                .product(name: "IETF RFC 2045", package: "ietf-rfc-2045"),
                .product(name: "IETF RFC 2046", package: "ietf-rfc-2046"),
                .product(name: "IETF RFC 5322", package: "ietf-rfc-5322"),
            ]
        ),
        .target(
            name: "IETF RFC 2387 Foundation Integration",
            dependencies: [
                .target(name: "IETF RFC 2387"),
                .product(name: "IETF RFC 2045", package: "ietf-rfc-2045"),
                .product(
                    name: "IETF RFC 2045 Foundation Integration",
                    package: "ietf-rfc-2045"
                ),
                .product(name: "IETF RFC 2046", package: "ietf-rfc-2046"),
                .product(
                    name: "IETF RFC 2046 Foundation Integration",
                    package: "ietf-rfc-2046"
                ),
                .product(name: "IETF RFC 5322", package: "ietf-rfc-5322"),
                .product(
                    name: "IETF RFC 5322 Foundation Integration",
                    package: "ietf-rfc-5322"
                ),
            ]
        ),
        .target(
            name: "IETF RFC 2387 Coder",
            dependencies: [
                .target(name: "IETF RFC 2387"),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Coder"])),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Coder"])),
                .product(name: "Cursor", package: "cursor", condition: .when(traits: ["Coder"])),
                .product(name: "Parser", package: "parser", condition: .when(traits: ["Coder"])),
                .product(name: "Serializer", package: "serializer", condition: .when(traits: ["Coder"])),
                .product(name: "IETF RFC 2045", package: "ietf-rfc-2045", condition: .when(traits: ["Coder"])),
                .product(name: "IETF RFC 2046", package: "ietf-rfc-2046", condition: .when(traits: ["Coder"])),
                .product(name: "IETF RFC 5322", package: "ietf-rfc-5322", condition: .when(traits: ["Coder"])),
                .product(name: "Binary", package: "binary", condition: .when(traits: ["Coder"])),
            ]
        ),
        .testTarget(
            name: "IETF RFC 2387 Tests",
            dependencies: [
                .target(name: "IETF RFC 2387"),
                .product(name: "Byte", package: "byte"),
                .product(name: "IETF RFC 2045", package: "ietf-rfc-2045"),
                .product(name: "IETF RFC 2046", package: "ietf-rfc-2046"),
                .product(name: "IETF RFC 5322", package: "ietf-rfc-5322"),
                .product(name: "IETF RFC 6838", package: "ietf-rfc-6838"),
            ]
        ),
        .testTarget(
            name: "IETF RFC 2387 Foundation Integration Tests",
            dependencies: [
                .target(name: "IETF RFC 2387"),
                .target(name: "IETF RFC 2387 Foundation Integration"),
                .product(name: "Byte", package: "byte"),
                .product(name: "IETF RFC 2045", package: "ietf-rfc-2045"),
                .product(name: "IETF RFC 2046", package: "ietf-rfc-2046"),
                .product(name: "IETF RFC 5322", package: "ietf-rfc-5322"),
            ]
        ),
        .testTarget(
            name: "IETF RFC 2387 Coder Tests",
            dependencies: [
                .target(name: "IETF RFC 2387"),
                .target(name: "IETF RFC 2387 Coder"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Coder", package: "coder"),
                .product(name: "Cursor", package: "cursor"),
                .product(name: "IETF RFC 2045", package: "ietf-rfc-2045"),
                .product(name: "IETF RFC 2046", package: "ietf-rfc-2046"),
                .product(name: "IETF RFC 5322", package: "ietf-rfc-5322"),
                .product(name: "IETF RFC 6838", package: "ietf-rfc-6838"),
                .product(name: "Binary", package: "binary"),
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
