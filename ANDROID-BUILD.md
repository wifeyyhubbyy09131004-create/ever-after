# Ever After — Android APK

Ever After is packaged with Capacitor while retaining the existing web interface and Supabase backend.

## App identity

- Display name: Ever After
- Android application ID: `com.everafter.ourlittleworld`
- Native wrapper: Capacitor 9
- Web entry point: `index.html`

## Build an installable debug APK

The repository includes a GitHub Actions workflow at **Actions → Build Ever After Android APK**.

1. Push or merge the Android packaging branch.
2. In GitHub, open the repository's **Actions** tab.
3. Select **Build Ever After Android APK**.
4. Choose **Run workflow** if it has not started automatically.
5. When the run succeeds, open it and download the `ever-after-android-debug` artifact.
6. Extract the ZIP and install `app-debug.apk` on an Android test device.

The debug APK is for private testing. A signed release build and a secure signing process are separate steps.

## Local build

Requirements: Node.js 22, Java 21, Android Studio and Android SDK.

```sh
npm install
npm run build:web
npx cap add android
npx cap sync android
cd android
./gradlew assembleDebug
```

The APK is written to `android/app/build/outputs/apk/debug/app-debug.apk`.

## Important behavior

- Supabase authentication and shared data still require internet access.
- Existing offline memory/draft behavior remains device-local.
- Browser notification prompts are not equivalent to native Android push notifications. Native notification integration and a server-side push sender are future work.
- This build packages the current app interface; it does not repair any existing web-app/backend issues automatically.
- Never put a Supabase service-role key or other server secret in the Android app. The existing public client key is intended for client-side use with properly configured Row Level Security.
