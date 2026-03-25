# Configuration
VERSION ?= 1.0.0
BUILD_NUMBER ?= $(shell git rev-list --count HEAD)
BUNDLE_NAME = JuliaSetCamera.app
BUILD_DIR = .build/arm64-apple-macosx/release
APP_DIR = $(BUILD_DIR)/$(BUNDLE_NAME)

metallib:
	mkdir -p .build
	xcrun metal -fcikernel -c Sources/JuliaKit/Filters/JuliaWarp.ci.metal \
		-o .build/JuliaWarp.air
	xcrun metallib --cikernel .build/JuliaWarp.air \
		-o Sources/JuliaKit/Filters/JuliaWarp.ci.metallib
	xcrun metal -fcikernel -c Sources/JuliaKit/Filters/ChromaticAberration.ci.metal \
		-o .build/ChromaticAberration.air
	xcrun metallib --cikernel .build/ChromaticAberration.air \
		-o Sources/JuliaKit/Filters/ChromaticAberration.ci.metallib

app: clean-app
	@echo "Building Julia Set Camera.app..."
	@echo "Version: $(VERSION) (build $(BUILD_NUMBER))"

	# Build release binary
	swift build -c release

	# Create app bundle structure
	mkdir -p $(APP_DIR)/Contents/MacOS
	mkdir -p $(APP_DIR)/Contents/Resources

	# Copy executable
	cp $(BUILD_DIR)/CameraDemo $(APP_DIR)/Contents/MacOS/

	# Copy resource bundle (Metal shaders)
	cp -R $(BUILD_DIR)/CameraDemo_JuliaKit.bundle $(APP_DIR)/Contents/Resources/

	# Generate Info.plist with version substitution
	sed -e 's/__VERSION__/$(VERSION)/g' \
	    -e 's/__BUILD_NUMBER__/$(BUILD_NUMBER)/g' \
	    Info.plist > $(APP_DIR)/Contents/Info.plist

	# Create PkgInfo
	echo -n "APPL????" > $(APP_DIR)/Contents/PkgInfo

	# Ad-hoc code sign
	codesign --force --deep --sign - $(APP_DIR)

	@echo "✅ App bundle created at: $(APP_DIR)"
	@echo "   Launch with: open $(APP_DIR)"

install: app
	@echo "Installing to /Applications..."
	cp -R $(APP_DIR) /Applications/
	@echo "✅ Installed to /Applications/$(BUNDLE_NAME)"

clean-app:
	rm -rf $(APP_DIR)

# --- iOS Targets ---

# Generate Xcode project from project.yml (requires xcodegen: brew install xcodegen)
xcodeproj:
	xcodegen generate
	@echo "Xcode project generated: JuliaSet.xcodeproj"
	@echo "Open with: open JuliaSet.xcodeproj"

# Build iOS app for device (requires Xcode project + signing)
ios-build: xcodeproj
	xcodebuild build \
		-project JuliaSet.xcodeproj \
		-scheme JuliaPhone \
		-destination 'generic/platform=iOS' \
		-configuration Release \
		CODE_SIGN_STYLE=Automatic

# Archive iOS app for TestFlight distribution
ios-archive: xcodeproj
	xcodebuild archive \
		-project JuliaSet.xcodeproj \
		-scheme JuliaPhone \
		-destination 'generic/platform=iOS' \
		-archivePath .build/JuliaPhone.xcarchive \
		CODE_SIGN_STYLE=Automatic
	@echo "Archive created at: .build/JuliaPhone.xcarchive"
	@echo ""
	@echo "To upload to TestFlight, run:"
	@echo "  make ios-upload"

# Export IPA from archive
ios-export: ios-archive
	xcodebuild -exportArchive \
		-archivePath .build/JuliaPhone.xcarchive \
		-exportPath .build/JuliaPhone-export \
		-exportOptionsPlist ExportOptions.plist
	@echo "IPA exported to: .build/JuliaPhone-export/"

# Upload to App Store Connect / TestFlight (requires xcrun altool or Transporter)
ios-upload:
	@if [ ! -d ".build/JuliaPhone.xcarchive" ]; then \
		echo "No archive found. Run 'make ios-archive' first."; \
		exit 1; \
	fi
	@echo "Upload options:"
	@echo "  1. Open archive in Xcode Organizer (recommended):"
	@echo "     open .build/JuliaPhone.xcarchive"
	@echo ""
	@echo "  2. Use Xcode's 'Distribute App' workflow from Organizer"
	@echo "     (Xcode > Window > Organizer > select archive > Distribute App > TestFlight)"

clean-ios:
	rm -rf .build/JuliaPhone.xcarchive .build/JuliaPhone-export
	rm -rf JuliaSet.xcodeproj

.PHONY: metallib app install clean-app xcodeproj ios-build ios-archive ios-export ios-upload clean-ios
