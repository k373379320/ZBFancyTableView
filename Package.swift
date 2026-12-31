// swift-tools-version: 5.7
import PackageDescription

let package = Package(
    name: "ZBFancyTableView",
    platforms: [.iOS(.v12)],
    products: [
        .library(name: "ZBFancyTableView", targets: ["ZBFancyTableView"])
    ],
    targets: [
        .target(
            name: "ZBFancyTableView",
            path: "ZBFancyTableView/Classes/ZBFancyTableView",
            publicHeadersPath: ".",
            linkerSettings: [.linkedFramework("UIKit")]
        )
    ]
)
