// swift-tools-version: 6.2
import PackageDescription
import Foundation

// 本地联调显式启用。发布的仓库和 SwiftPM 的远端检出默认使用 GitHub。
private let packageRoot = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
private let useLocalPackages = FileManager.default.fileExists(
    atPath: packageRoot.appendingPathComponent(".use-local-packages").path
)

private func sharedPackage(_ name: String) -> Package.Dependency {
    if useLocalPackages {
        return .package(path: "../\(name)")
    }
    return .package(url: "https://github.com/Fushanshui-j/\(name).git", branch: "master")
}

let package = Package(
    name: "MKAlertController",
    platforms: [.iOS(.v16)],
    products: [.library(name: "MKAlertController", targets: ["MKAlertController"])],
    dependencies: [
        sharedPackage("MKExtensions"),
        sharedPackage("MKImageTitleButton"),
        .package(url: "https://github.com/SnapKit/SnapKit.git", from: "6.0.0"),
        .package(url: "https://github.com/efremidze/VisualEffectView", from: "6.0.0")
    ],
    targets: [
        .target(name: "MKAlertController", dependencies: [
            .product(name: "MKExtensions", package: "MKExtensions"),
            .product(name: "MKImageTitleButton", package: "MKImageTitleButton"),
            .product(name: "SnapKit", package: "SnapKit"),
            .product(name: "VisualEffectView", package: "VisualEffectView")
        ], path: "MKAlertController/Classes"),
        .testTarget(name: "MKAlertControllerTests", dependencies: ["MKAlertController"])
    ]
)
