# Ever After — Android preview build

This branch builds a separate Android preview app so the existing Ever After installation stays untouched.

## Preview identity

- Display name: Ever After Preview
- Android application ID: `com.everafter.ourlittleworld.preview`
- Native wrapper: Capacitor 9
- Web entry point: `index.html`

The preview uses the QOL web app from the Android packaging branch and includes the floral Android launcher resources. Because the package ID is different, it can be installed beside the existing Ever After app.

## Build and install

1. Open **Actions → Build Ever After Android APK**.
2. Open the workflow run from the `feat/android-preview-qol` branch.
3. Download the `ever-after-preview-android-debug` artifact after the run succeeds.
4. Extract the ZIP and install `app-debug.apk`.

Keep the original Ever After app installed. The preview app should appear separately as **Ever After Preview**.

## Important behavior

- Supabase authentication and shared data still require internet access.
- This preview packages the current QOL web app; it does not independently repair backend or web-app issues.
- Browser notification prompts are not equivalent to native Android push notifications. Native notification integration and a server-side push sender are future work.
- Never put a Supabase service-role key or other server secret in the Android app.
- The debug APK is for private testing, not public release.
