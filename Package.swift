// swift-tools-version:5.7
import PackageDescription

let package = Package(
    name: "TaboolaSDK-AdMob",
    platforms: [
        // TaboolaSDK's Swift package requires iOS 15, so the adapter package can't declare less.
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "TaboolaSDK-AdMob",
            type: .static,
            targets: ["TaboolaSDK-AdMob"]
        )
    ],
    dependencies: [
        .package(
            url: "https://github.com/googleads/swift-package-manager-google-mobile-ads",
            "13.0.0"..<"14.0.0"
        ),
        // 4.3.2 is the first TaboolaSDK where a banner honours the mediatedVia extra property.
        .package(
            url: "https://github.com/taboola/taboola-spm-ios-sdk",
            from: "4.3.2"
        )
    ],
    targets: [
        .target(
            name: "TaboolaSDK-AdMob",
            dependencies: [
                .product(name: "GoogleMobileAds", package: "swift-package-manager-google-mobile-ads"),
                .product(name: "TaboolaSDK", package: "taboola-spm-ios-sdk")
            ],
            path: "TBLAdMobAdapter",
            // Only the class publishers configure in the AdMob dashboard is public.
            publicHeadersPath: "include"
        )
    ]
)
