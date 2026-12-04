# Build the AFTERLIFE test APK using GitHub Actions

This project now includes `.github/workflows/android-apk.yml`. It asks GitHub Actions to export a **debug/test APK** using Godot 4.3.0 and attach it as a downloadable workflow artifact.

## Phone-only steps

1. Sign in to GitHub in your browser and create a new **public or private** repository named `AFTERLIFE`.
2. Upload the **contents** of this project folder to the repository's root. The `.github/workflows/android-apk.yml` file must be included. If uploading through GitHub's web interface, make sure hidden `.github` folders are included; if the mobile upload UI hides them, use GitHub's web interface in desktop-site mode or GitHub's file editor to create the workflow file at the exact path.
3. Open the repository's **Actions** tab and select **Build AFTERLIFE Android test APK**.
4. If the workflow has not started automatically, choose **Run workflow**.
5. Wait for the workflow run to finish successfully. Open the completed run, scroll to **Artifacts**, and download `AFTERLIFE-Android-test-APK`.
6. Extract the downloaded artifact ZIP. It contains `AFTERLIFE-debug.apk`. Open it on the Redmi 9A and allow installation from the browser/files app if Android asks.

## Important

- This workflow builds a **debug test APK**, not a Play Store release.
- The build can fail if the project has GDScript/runtime issues or if the Godot container's Android export setup changes. Check the Actions log for the first error.
- A successful export does not prove the game runs smoothly. Install and test it on the Redmi 9A.
- Do not share signing passwords or private keys. This debug build does not require you to provide a release signing key.
