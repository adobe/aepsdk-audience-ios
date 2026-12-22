export EXTENSION_NAME = AEPAudience
PROJECT_NAME = $(EXTENSION_NAME)
SCHEME_NAME_XCFRAMEWORK = AEPAudience

# Tests run from the SPM test project (AEPAudience as a local package, AEPCore by URL).
TEST_PROJECT = TestApps/AEPAudienceSPMTests/AEPAudienceSPMTests.xcodeproj
TEST_SCHEME = AEPAudienceSPMTests
# The sample app lives in an SPM project (AEPAudience local, AEPCore by URL).
SAMPLE_APPS_PROJECT = TestApps/AEPAudienceTestApps.xcodeproj
TEST_DERIVED_DATA ?= build/out

# AEPAudience.xcodeproj builds the release XCFramework against the released core XCFrameworks.
# `make setup-deps` downloads them from the aepsdk-core-ios GitHub release into $(DEPS_DIR) (gitignored).
# They are linked with "Do Not Embed", so AEPAudience.xcframework only references them through @rpath.
AEPCORE_VERSION ?= 5.13.0
DEPS_DIR = .deps
DEPS_XCFRAMEWORKS = AEPCore AEPServices AEPRulesEngine AEPIdentity
DEPS_RELEASE_URL = https://github.com/adobe/aepsdk-core-ios/releases/download/$(AEPCORE_VERSION)

CURR_DIR := ${CURDIR}
SIMULATOR_ARCHIVE_PATH = $(CURR_DIR)/build/ios_simulator.xcarchive/Products/Library/Frameworks/
SIMULATOR_ARCHIVE_DSYM_PATH = $(CURR_DIR)/build/ios_simulator.xcarchive/dSYMs/
IOS_ARCHIVE_PATH = $(CURR_DIR)/build/ios.xcarchive/Products/Library/Frameworks/
IOS_ARCHIVE_DSYM_PATH = $(CURR_DIR)/build/ios.xcarchive/dSYMs/

TEST_APP_IOS_SCHEME = AudienceSampleApp

IOS_DEVICE_NAME ?= iPhone 18 Pro
# If OS version is not specified, uses the first device name match in the list of available simulators
IOS_VERSION ?=
ifeq ($(strip $(IOS_VERSION)),)
    IOS_DESTINATION = "platform=iOS Simulator,name=$(IOS_DEVICE_NAME)"
else
    IOS_DESTINATION = "platform=iOS Simulator,name=$(IOS_DEVICE_NAME),OS=$(IOS_VERSION)"
endif

FUNCTIONAL_TESTS = AEPAudienceTests/AudienceManagerFunctionalTests

setup: setup-deps

# Downloads the pinned core release XCFrameworks into $(DEPS_DIR). Re-downloads when AEPCORE_VERSION changes.
setup-deps:
	@if [ "$$(cat "$(DEPS_DIR)/.version" 2>/dev/null)" = "$(AEPCORE_VERSION)" ]; then \
		echo "Core XCFrameworks $(AEPCORE_VERSION) already in $(DEPS_DIR)"; \
	else \
		set -e; \
		rm -rf "$(DEPS_DIR)" && mkdir -p "$(DEPS_DIR)"; \
		for f in $(DEPS_XCFRAMEWORKS); do \
			echo "Downloading $$f.xcframework $(AEPCORE_VERSION)"; \
			curl -sSfL -o "$(DEPS_DIR)/$$f.xcframework.zip" "$(DEPS_RELEASE_URL)/$$f.xcframework.zip"; \
			unzip -q -o "$(DEPS_DIR)/$$f.xcframework.zip" -d "$(DEPS_DIR)"; \
			rm "$(DEPS_DIR)/$$f.xcframework.zip"; \
		done; \
		echo "$(AEPCORE_VERSION)" > "$(DEPS_DIR)/.version"; \
	fi

clean-deps:
	rm -rf "$(DEPS_DIR)"

open: setup-deps
	open $(PROJECT_NAME).xcodeproj

open-tests:
	open $(TEST_PROJECT)

open-app:
	open $(SAMPLE_APPS_PROJECT)

test-ios: clean-ios-test-files
	@echo "######################################################################"
	@echo "### Testing iOS"
	@echo "######################################################################"
	xcodebuild test -project $(TEST_PROJECT) -scheme $(TEST_SCHEME) -destination $(IOS_DESTINATION) -derivedDataPath "$(TEST_DERIVED_DATA)" -resultBundlePath iosresults.xcresult -enableCodeCoverage YES

# Builds the AEPAudience framework target in Swift 6 language mode. AEPAUDIENCE_SWIFT_VERSION is only
# read by that target, so the prebuilt core XCFrameworks keep their own modes.
build-swift6: setup-deps
	xcodebuild build -project $(PROJECT_NAME).xcodeproj -scheme $(PROJECT_NAME) -destination 'generic/platform=iOS Simulator' -derivedDataPath "$(TEST_DERIVED_DATA)-swift6" AEPAUDIENCE_SWIFT_VERSION=6.0

test-swift6-consumer:
	sh ./Script/test-swift6-consumer.sh

# Verifies the package still builds with the minimum supported toolchain (run on Xcode 15.4 in CI).
# Uses `swift build` because `xcodebuild -scheme` opens AEPAudience.xcodeproj when it sits next to Package.swift.
build-min-toolchain:
	swift build --scratch-path build/min-toolchain-ios --sdk "$$(xcrun --sdk iphonesimulator --show-sdk-path)" --triple arm64-apple-ios15.0-simulator

unit-test-ios:
	rm -rf build/reports/iosUnitResults.xcresult
	@echo "######################################################################"
	@echo "### Unit Testing iOS"
	@echo "######################################################################"
	xcodebuild test -project $(TEST_PROJECT) -scheme $(TEST_SCHEME) -destination $(IOS_DESTINATION) -derivedDataPath "$(TEST_DERIVED_DATA)" -resultBundlePath build/reports/iosUnitResults.xcresult -enableCodeCoverage YES -skip-testing:$(FUNCTIONAL_TESTS)

functional-test-ios:
	rm -rf build/reports/iosFunctionalResults.xcresult
	@echo "######################################################################"
	@echo "### Functional Testing iOS"
	@echo "######################################################################"
	xcodebuild test -project $(TEST_PROJECT) -scheme $(TEST_SCHEME) -destination $(IOS_DESTINATION) -derivedDataPath "$(TEST_DERIVED_DATA)" -resultBundlePath build/reports/iosFunctionalResults.xcresult -enableCodeCoverage YES -only-testing:$(FUNCTIONAL_TESTS)

archive: clean setup-deps
	@echo "######################################################################"
	@echo "### Generating iOS Frameworks for $(PROJECT_NAME)"
	@echo "######################################################################"
	xcodebuild archive -project $(PROJECT_NAME).xcodeproj -scheme $(PROJECT_NAME) -archivePath "./build/ios.xcarchive" -sdk iphoneos -destination="iOS" SKIP_INSTALL=NO BUILD_LIBRARIES_FOR_DISTRIBUTION=YES
	xcodebuild archive -project $(PROJECT_NAME).xcodeproj -scheme $(SCHEME_NAME_XCFRAMEWORK) -archivePath "./build/ios_simulator.xcarchive" -sdk iphonesimulator -destination="iOS Simulator" SKIP_INSTALL=NO BUILD_LIBRARIES_FOR_DISTRIBUTION=YES
	xcodebuild -create-xcframework -framework $(SIMULATOR_ARCHIVE_PATH)$(PROJECT_NAME).framework -debug-symbols $(SIMULATOR_ARCHIVE_DSYM_PATH)$(EXTENSION_NAME).framework.dSYM -framework $(IOS_ARCHIVE_PATH)$(PROJECT_NAME).framework -debug-symbols $(IOS_ARCHIVE_DSYM_PATH)$(EXTENSION_NAME).framework.dSYM -output ./build/$(PROJECT_NAME).xcframework

zip:
	cd build && zip -r -X $(PROJECT_NAME).xcframework.zip $(PROJECT_NAME).xcframework/
	swift package compute-checksum build/$(PROJECT_NAME).xcframework.zip

build-app:
	@echo "######################################################################"
	@echo "### Building $(TEST_APP_IOS_SCHEME)"
	@echo "######################################################################"
	xcodebuild clean build -project $(SAMPLE_APPS_PROJECT) -scheme $(TEST_APP_IOS_SCHEME) -destination 'generic/platform=iOS Simulator' -derivedDataPath "$(TEST_DERIVED_DATA)" CODE_SIGNING_ALLOWED=NO

clean:
	rm -rf ./build

clean-ios-test-files:
	rm -rf iosresults.xcresult

lint:
	swiftlint lint AEPAudience/Sources

lint-autocorrect:
	swiftlint --fix

# release checks
# make check-version VERSION=5.0.0
check-version:
	sh ./Script/version.sh $(VERSION)

test-SPM-integration:
	sh ./Script/test-SPM.sh

# Verifies Package.swift ships no test code, every test file is in the SPM test project and
# the framework project compiles the same sources as Package.swift.
check-test-setup:
	sh ./Script/check-test-setup.sh

# Standard target names called by the aepsdk-commons SPM workflow. AEPAudience has no tvOS support.
unit-test-tvos functional-test-tvos:
	@echo "AEPAudience supports iOS only; skipping $@."

# CocoaPods is no longer supported. These no-op targets are kept until aepsdk-commons is fixed:
# the shared workflows (ios-setup-dependencies-action, ios-release.yml) still call them.
ci-pod-install:
	@echo "CocoaPods is no longer supported; skipping pod install."

test-podspec:
	@echo "CocoaPods is no longer supported; skipping podspec verification."

# make bump-versions from='3\.1\.0' to=3.1.1
bump-versions:
	(LC_ALL=C find . -type f -name 'project.pbxproj' -exec sed -i '' 's/$(from)/$(to)/' {} +)
	(LC_ALL=C find . -type f -name '*.swift' -exec sed -i '' 's/$(from)/$(to)/' {} +)
