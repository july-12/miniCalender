// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MiniCalendar",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "MiniCalendar", targets: ["MiniCalendar"])
    ],
    dependencies: [
        .package(url: "https://github.com/6tail/lunar-swift.git", from: "1.2.0")
    ],
    targets: [
        .executableTarget(
            name: "MiniCalendar",
            dependencies: [
                .product(name: "LunarSwift", package: "lunar-swift")
            ]
        ),
        .testTarget(
            name: "MiniCalendarTests",
            dependencies: ["MiniCalendar"]
        )
    ]
)
