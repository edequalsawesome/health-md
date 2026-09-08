# Personal Apple build

This fork tracks upstream Health.md 3.4.0 at `2c391dc040bc4f19bb22e41b575b55522234ebe5`. The Apple app uses `com.edequalsawesome.healthmd`, with matching widget/watch companion IDs and app groups. Original attribution and the AGPL license remain in place.

## Distribution differences

- All local export actions are available without purchases, quotas, receipts, or account checks. Health permissions, destination access, and direct-device pairing still apply.
- Catppuccin Latte follows light appearance; Mocha follows dark appearance, with mauve accents. Light-mode mauve and status shades are darkened for readable text on tinted controls; Watch uses Mocha. Palette source: [Catppuccin](https://github.com/catppuccin/catppuccin).
- Pricing analytics and both upstream notification workers are disabled by default. Local scheduling, foreground catch-up, notifications, Shortcuts, and direct connections remain available. iOS decides when background tasks run; scheduled execution is not an exact-time guarantee.
- Server-triggered scheduling and CLI remote wake are unavailable without separately configured infrastructure. The original author's worker cannot deliver notifications for this app's signing identity.
- Connected-provider OAuth remains unavailable unless explicitly configured. This personal build does not bundle broker credentials.
- Android already has an unrestricted F-Droid distribution; no export schema or cross-platform protocol changes are made here.

The theme also corrects an upstream alpha-order bug: dialog scrims now dim the background, and subtle selection fills use translucent mauve. Generated SwiftUI asset extensions are disabled because populating `AccentColor` generates a `Color.accent` property that conflicts with the existing shared token; typed asset resources remain available.

## Prepare and test

Run from the repository root. Install Xcode and an iOS Simulator runtime, plus rustup. The repository pins and installs the required Rust toolchain and Apple targets.

```sh
export PATH="/opt/homebrew/opt/rustup/bin:$PATH"
make -C apps/apple prepare-healthmd-core-rust
make -C apps/apple test
make -C apps/apple check-apns-scheduling
```

The APNs preflight for this fork checks that hosted notification services are disabled by default while the local scheduler remains wired. It does not assert that a hosted service is deployed.

## TestFlight preparation

Use the paid Apple Developer team that owns `com.edequalsawesome.healthmd`. Xcode needs the corresponding signing identity and profiles, including the app/widget and watch/watch-widget app groups. Keep the phone and watch groups separate. Authenticate `asc` with an App Store Connect API key stored in the system Keychain; never commit private keys or credential files.

Before archiving, use `asc builds next-build-number` for the existing App Store Connect app and commit the chosen build number in the project. Run validation/reviews and commit/push the exact source being built. Keep the worktree clean. These commands prepare a local TestFlight artifact; they do not submit an App Store release.

```sh
xcodebuild -project apps/apple/HealthMd.xcodeproj \
  -scheme HealthMd -configuration Release \
  -destination 'generic/platform=iOS' \
  -archivePath apps/apple/build/HealthMd.xcarchive \
  -allowProvisioningUpdates archive

xcodebuild -exportArchive \
  -archivePath apps/apple/build/HealthMd.xcarchive \
  -exportOptionsPlist apps/apple/ExportOptions.plist \
  -exportPath apps/apple/build/testflight \
  -allowProvisioningUpdates
```

Export keeps `manageAppVersionAndBuildNumber` disabled so Xcode preserves the committed build number. Verify both the archive and exported IPA version/build, all embedded bundle IDs, signing team, app-group entitlements, and absence of OAuth broker credentials. Save its exact source commit with the artifact. A build produced with `CODE_SIGNING_ALLOWED=NO` is useful for validation but cannot be uploaded to TestFlight.

Upstream production release workflows retain their own release-ledger requirements and are not the personal TestFlight upload path. Do not trigger them to upload this fork or supply the original author's credentials.
