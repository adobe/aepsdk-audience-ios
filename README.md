# Adobe Experience Platform Audience SDK

[![SPM](https://img.shields.io/github/v/release/adobe/aepsdk-audience-ios?label=SPM&logo=apple&logoColor=white&color=orange)](https://github.com/adobe/aepsdk-audience-ios/releases) 
[![CircleCI](https://img.shields.io/circleci/project/github/adobe/aepsdk-audience-ios/main.svg?logo=circleci&label=Build)](https://circleci.com/gh/adobe/workflows/aepsdk-audience-ios) 
[![Code Coverage](https://img.shields.io/codecov/c/github/adobe/aepsdk-audience-ios/main.svg?logo=codecov&label=Coverage)](https://codecov.io/gh/adobe/aepsdk-audience-ios/branch/main)

## About this project

The AEPAudience extension represents the Audience Manager Adobe Experience Platform SDK that is required for updating audience profiles for users and retrieving user segment information from your mobile app.

## Requirements
- Xcode 15.3 (or newer)
- Swift 5.10 (or newer)

## Installation
AEPAudience is distributed through Swift Package Manager only. CocoaPods is no longer supported.

### [Swift Package Manager](https://github.com/apple/swift-package-manager)

To add the AEPAudience Package to your application, from the Xcode menu select:

`File > Add Packages...`

> **Note** 
>  The menu options may vary depending on the version of Xcode being used.

Enter the URL for the AEPAudience package repository: `https://github.com/adobe/aepsdk-audience-ios.git`.

When prompted, input a specific version or a range of versions for Version rule.

Alternatively, if your project has a `Package.swift` file, you can add AEPAudience directly to your dependencies:

```
dependencies: [
    .package(url: "https://github.com/adobe/aepsdk-audience-ios.git", .upToNextMajor(from: "5.0.0"))
]
```

### Binaries

Run `make archive` from the root directory to generate `AEPAudience.xcframework` under the `build` folder. It is built against the released core XCFrameworks, which `make setup-deps` downloads into `.deps`. Drag and drop `AEPAudience.xcframework` and the AEPCore, AEPServices, AEPRulesEngine and AEPIdentity `.xcframeworks` to your app target in Xcode.

## Development

| Project | Purpose |
| --- | --- |
| `TestApps/AEPAudienceSPMTests/AEPAudienceSPMTests.xcodeproj` | Unit and functional tests. Uses this checkout as a local package and resolves AEPCore by URL |
| `TestApps/AEPAudienceTestApps.xcodeproj` | Sample app (`AudienceSampleApp`) |
| `AEPAudience.xcodeproj` | Framework target used only to build the release XCFramework |

```bash
make unit-test-ios          # run the unit tests on an iOS simulator
make functional-test-ios    # run the functional tests on an iOS simulator
make check-test-setup       # check the package manifest, test project membership and framework project sources
make build-app              # build the sample app
make archive                # build AEPAudience.xcframework (runs make setup-deps)
make build-swift6           # build the AEPAudience target in Swift 6 language mode
make test-SPM-integration
```

The shared [aepsdk-commons](https://github.com/adobe/aepsdk-commons) release workflow still calls CocoaPods steps, so the no-op `make ci-pod-install` and `make test-podspec` targets are kept until those steps become optional.

## Documentation

Additional documentation for usage and SDK architecture can be found under the [Documentation](Documentation) directory.

## Contributing

Contributions are welcomed! Read the [Contributing Guide](./.github/CONTRIBUTING.md) for more information.

## Licensing

This project is licensed under the Apache V2 License. See [LICENSE](LICENSE) for more information.
