# Capacitor — real native device features

Goal: real camera, GPS, push, files, haptics — with a **web fallback** so the same code runs in
the browser during dev. Every feature checks `Capacitor.isNativePlatform()` and degrades cleanly.

## Setup
```bash
cd app
npm i @capacitor/core @capacitor/cli
npx cap init "{{App}}" "{{bundleId}}" --web-dir=dist
npm run build && npx cap add android          # add ios too if requested
npx cap sync
```
`capacitor.config.ts`:
```ts
import type { CapacitorConfig } from '@capacitor/cli'
const config: CapacitorConfig = {
  appId: '{{bundleId}}',            // e.g. com.acme.app
  appName: '{{App}}',
  webDir: 'dist',
  server: { androidScheme: 'https' },
  plugins: { SplashScreen: { launchShowDuration: 600 } },
}
export default config
```

## Golden rule for the APK
Build the web bundle with the **real API domain**, because Capacitor serves the app from
`https://localhost` and will NOT proxy your API. In `.env.production`:
`VITE_API_URL=https://api.{{domain}}/api/v1`. Then `npm run build && npx cap sync`.

## Plugins to install (only what the brief needs)
```bash
npm i @capacitor/camera @capacitor/geolocation @capacitor/filesystem \
      @capacitor/preferences @capacitor/network @capacitor/device \
      @capacitor/haptics @capacitor/share @capacitor/status-bar \
      @capacitor/splash-screen @capacitor/app @capacitor/push-notifications
# scanner (optional): npm i @capacitor-mlkit/barcode-scanning
```

## Camera (photo + gallery) with web fallback
```ts
import { Capacitor } from '@capacitor/core'
import { Camera, CameraResultType, CameraSource } from '@capacitor/camera'

export async function takePhoto(): Promise<Blob> {
  if (Capacitor.isNativePlatform()) {
    const p = await Camera.getPhoto({
      quality: 80, resultType: CameraResultType.Uri,
      source: CameraSource.Prompt, // camera or gallery
    })
    return await (await fetch(p.webPath!)).blob()
  }
  // web fallback: <input type="file" accept="image/*" capture>
  return await pickFileFromInput('image/*')
}
```
Feed the blob into an in-app cropper (canvas) before upload — never upload raw multi-MB photos.

## Geolocation with permission + fallback
```ts
import { Geolocation } from '@capacitor/geolocation'
export async function getPosition() {
  const perm = await Geolocation.checkPermissions().catch(() => null)
  if (perm && perm.location !== 'granted') await Geolocation.requestPermissions()
  const pos = await Geolocation.getCurrentPosition({ enableHighAccuracy: true, timeout: 10000 })
  return { lat: pos.coords.latitude, lng: pos.coords.longitude }
}
// web: navigator.geolocation.getCurrentPosition(...) is used automatically by the plugin.
```

## Push notifications (FCM) — scaffold now, key later
```ts
import { PushNotifications } from '@capacitor/push-notifications'
export async function registerPush(saveToken: (t: string) => void) {
  if (!Capacitor.isNativePlatform()) return
  const perm = await PushNotifications.requestPermissions()
  if (perm.receive !== 'granted') return
  await PushNotifications.register()
  PushNotifications.addListener('registration', (t) => saveToken(t.value)) // POST to /device-tokens
  PushNotifications.addListener('pushNotificationReceived', () => {/* refresh in-app center */})
}
```
Backend keeps a `device_tokens` table and a best-effort `PushService` that no-ops without
`FCM_SERVER_KEY`. Add `google-services.json` to `android/app/` when Firebase is ready.

## Android permissions — `android/app/src/main/AndroidManifest.xml`
Add only those you use:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.CAMERA"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.READ_MEDIA_IMAGES"/>
```
iOS: add `NSCameraUsageDescription`, `NSLocationWhenInUseUsageDescription`,
`NSPhotoLibraryUsageDescription` to `Info.plist` with human-readable reasons.

## Other useful patterns
- **Preferences** for the auth token (survives app restarts): `Preferences.set/get`.
- **Network** to show an offline banner and pause polling.
- **Haptics** on key actions (`Haptics.impact`) — subtle, not on every tap.
- **StatusBar / SplashScreen** for a native feel; hide splash after `bootstrap()` resolves.
- **App** listeners: `backButton` (Android) to close sheets before exiting; `appUrlOpen` for deep links.

## Build the APK
```bash
cd app && npm run build && npx cap sync android
cd android && ./gradlew assembleDebug   # JAVA_HOME must be JDK 17
# APK at android/app/build/outputs/apk/debug/app-debug.apk
```
For a release build, generate a keystore, configure signing in `android/app/build.gradle`,
and `./gradlew assembleRelease`. Reinstall on device with `adb install -r <apk>`.
```
