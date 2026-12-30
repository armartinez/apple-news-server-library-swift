// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "AppleNewsServerLibrary",
    platforms: [
        .macOS(.v13)  // And other server environments
    ],
    products: [
        .library(
            name: "AppleNewsServerLibrary",
            targets: ["AppleNewsServerLibrary"])
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-crypto.git", "1.0.0"..<"5.0.0"),
        .package(url: "https://github.com/apple/swift-nio", from: "2.0.0"),
        .package(url: "https://github.com/swift-server/async-http-client.git", from: "1.21.0"),
    ],
    targets: [
        .target(
            name: "AppleNewsServerLibrary",
            dependencies: [
                .product(name: "Crypto", package: "swift-crypto"),
                .product(name: "AsyncHTTPClient", package: "async-http-client"),
                .product(name: "NIOFoundationCompat", package: "swift-nio"),
                .product(name: "NIOHTTP1", package: "swift-nio"),
            ]),
        .testTarget(
            name: "AppleNewsServerLibraryTests",
            dependencies: ["AppleNewsServerLibrary"],
            resources: [.copy("resources")]
        ),
    ]
)
