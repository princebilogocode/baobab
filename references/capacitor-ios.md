# Capacitor — iOS variant

Same web code as Android, but the native shell is built with **Xcode on macOS**. You cannot produce
a signed `.ipa` on Windows or Linux. On Windows: write all the code + config here, then build the
`.ipa` on a Mac (a colleague's machine or a macOS CI runner such as GitHub Actions `macos-latest`).
Everything below is honest about that boundary.

## Prerequisites (macOS)
- macOS + **Xcode** (from the App Store) + Command Line Tools (`xcode-select --install`).
- **CocoaPods**: `sudo gem install cocoapods` (or `brew install cocoapods`).
- An **Apple Developer account** for device installs / TestFlight / App Store (free account works
  for a personal on-device build with a 7-day provisioning profile).

## Add the iOS platform
```bash
cd app
npm run build
npx cap add ios
npx cap sync ios          # installs pods, copies the web build
npx cap open ios          # opens the project in Xcode
```
This creates `app/ios/App/App.xcworkspace`. Always open the **.xcworkspace**, never the .xcodeproj.

## Permissions — `ios/App/App/Info.plist`
Add a human-readable reason string for each capability you use (Apple rejects apps without them):
```xml
<key>NSCameraUsageDescription</key>
<string>Pour prendre une photo de profil et vos documents.</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Pour choisir une image depuis votre galerie.</string>
<key>NSPhotoLibraryAddUsageDescription</key>
<string>Pour enregistrer une image dans votre galerie.</string>
<key>NSLocationWhenInUseUsageDescription</key>
<string>Pour vous proposer les prestataires proches de vous.</string>
<key>NSMicrophoneUsageDescription</key>
<string>Pour enregistrer une note vocale (si activé).</string>
```
Same JS as Android (`references/capacitor-native.md`) — the plugins pick the iOS implementation
automatically. `Capacitor.getPlatform()` returns `'ios'`.

## Push notifications on iOS (APNs, not FCM directly)
- iOS push goes through **APNs**. In Xcode: target **App** → **Signing & Capabilities** → add
  **Push Notifications** and **Background Modes → Remote notifications**.
- Create an **APNs Auth Key (.p8)** in the Apple Developer portal. If you use Firebase for a single
  cross-platform pipeline, upload that `.p8` to the Firebase project and add `GoogleService-Info.plist`
  to `ios/App/App/` in Xcode. The same `@capacitor/push-notifications` code registers the device.
- Physical device required — the simulator does not deliver remote push.

## Signing
- Xcode → target **App** → **Signing & Capabilities** → check **Automatically manage signing**,
  pick your **Team**. Set a unique **Bundle Identifier** (matches `appId` in `capacitor.config.ts`).
- For CI/unattended builds, set up a distribution certificate + provisioning profile and an
  `ExportOptions.plist`.

## Build & run
- **Simulator / device from Xcode**: select a target and press ▶︎. Fastest for iteration.
- **Command line (macOS)**:
```bash
# Debug run on a booted simulator:
xcrun simctl list devices                 # find a UDID
npx cap run ios                           # Capacitor drives build+install on simulator/device

# Archive an .ipa (release), unattended:
cd ios/App
xcodebuild -workspace App.xcworkspace -scheme App -configuration Release \
  -archivePath build/App.xcarchive archive
xcodebuild -exportArchive -archivePath build/App.xcarchive \
  -exportOptionsPlist ExportOptions.plist -exportPath build/ipa
# -> build/ipa/App.ipa  (upload to TestFlight/App Store via Transporter or `xcrun altool`)
```

## After any web change
`npm run build && npx cap sync ios`, then rebuild in Xcode. Keep `VITE_API_URL` pointed at the real
API domain for release builds (the app is served from `capacitor://localhost` and won't proxy).

## CI shortcut (build iOS without owning a Mac)
Use GitHub Actions `runs-on: macos-latest`: checkout → `npm ci && npm run build` →
`npx cap sync ios` → import signing cert/profile from secrets → `xcodebuild archive` +
`-exportArchive`. Publishes the `.ipa` as an artifact. This is the realistic path for a Windows-based
author to still ship iOS.

**Ready-made workflow**: copy `templates/ci/build-mobile.yml` from this skill into your app's
`.github/workflows/`. It builds the Android APK on Ubuntu and the iOS IPA on `macos-latest`; if the
signing secrets are absent it falls back to an unsigned compile check so the pipeline still validates.

## Gotchas
- Open `.xcworkspace`, not `.xcodeproj`, or pods won't link.
- Re-run `npx cap sync ios` after adding any plugin (it runs `pod install`).
- Bundle identifier must match across `capacitor.config.ts`, Xcode, and the provisioning profile.
- `NSAppTransportSecurity`: production API must be HTTPS; don't ship ATS exceptions for real domains.
