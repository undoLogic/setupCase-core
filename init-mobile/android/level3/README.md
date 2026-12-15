# Android, level 3 native (init-mobile/android/level3)

SetupCase by undoLogic. Scaffolding and instructions for building a native Android app alongside a SetupCase CakePHP project.

> **Status (2026-12-14): partly built.** This README is the spec. `template/` and `init-android.sh` exist; the template builds a debug and an unsigned release APK (AGP 9.5.3, Gradle 9.9.4, Kotlin 2.5.0, Compose BOM 2026.12.00, compileSdk 37.1). The three-tab starter runs on the emulator; not yet tested on a real phone or in a client project. `build/Dockerfile` and `build-apk.sh` do not exist yet.

> **Disclaimer:** this is a starting point to get up and running, not a security promise. Review security yourself before shipping anything to real users.

---

## Where this fits: the three app levels

SetupCase projects pick the lowest level that does the job.

| Level | What it is | When |
|---|---|---|
| **1. Web + PWA** | The CakePHP app, installable to the home screen as a PWA. Works on iOS and Android. | Default. Almost every project. |
| **2. Store app (Capacitor)** | One shared web-based project packaged for iOS and Android, with small native plugins where needed. Separate project from the web app, kept slim, ongoing maintenance. | A CUSTOMER needs to be in the App Store / Play Store. |
| **3. Native (this folder)** | Kotlin for Android (Swift for iOS later). One project per platform, maintained separately. | The phone's hardware is the point (NFC, Bluetooth, background work), or an internal tool on one platform only. |

This folder is **level 3, Android**.

**Level 2** (Vue + Capacitor, shared iOS + Android) lives in `init-mobile/level2/` (moved from `mobile-template/`, not tested yet). It is a separate project and shares no code with this folder.

---

## Principles

1. **The app stays dumb.** All business logic lives in CakePHP: what needs doing, rendering, validation, logging. The app fetches JSON, does the hardware part, and reports back.
2. **Kotlin + Jetpack Compose** for all screens. No WebView unless a feature explicitly needs one.
3. **Android Studio for daily work**, Docker only for the clean release build. Nothing Android-related runs when you start the project's Docker.
4. **Template and project stay separate.** `init-mobile/android/level3/template/` is the boilerplate and is never edited for project work. The real app lives in `sourceFilesAndroid/`, the same way the web app lives in `sourceFiles/`.
5. **A dedicated test phone.** Never use a personal phone for USB debugging.
6. **The signing key is precious.** Out of git, backed up. Lose it and every installed phone must uninstall and reinstall.

---

## Folder structure

In SetupCase core (and copied into every project):

```
init-mobile/android/level3/
  README.md            this file
  template/            boilerplate Android Studio project (three-tab starter, Gradle wrapper, start-claude-from-base.sh)
  build/Dockerfile     toolchain image for clean builds (pinned versions)
  init-android.sh      copies template/ into sourceFilesAndroid/ (once per project)
  build-apk.sh         clean release build of sourceFilesAndroid/ in a throwaway container
  output/              built APKs (gitignored)
```

In the project root, next to the web app:

```
sourceFiles/           web app (CakePHP)
sourceFilesAndroid/    the real Android app, created from the template
```

A future iOS app would sit next to them as `sourceFilesIOS/`.

The signing keystore lives **outside the repo** (see section 7).

Add to the project root `.gitignore`:

```
init-mobile/android/level3/output/
sourceFilesAndroid/.gradle/
sourceFilesAndroid/build/
sourceFilesAndroid/app/build/
sourceFilesAndroid/local.properties
sourceFilesAndroid/keystore.properties
*.jks
*.keystore
```

---

## 1. Install Android Studio (Flatpak)

On Aurora / Fedora Silverblue, install it as a Flatpak:

```bash
flatpak install flathub com.google.AndroidStudio
```

Open it and run the setup wizard with the **Standard** options. It downloads the Android SDK to `~/Android/Sdk`.

Then make `adb` available in your normal terminal (and to Claude CLI) by adding this to `~/.bashrc`:

```bash
export ANDROID_HOME="$HOME/Android/Sdk"
export PATH="$ANDROID_HOME/platform-tools:$PATH"
```

The SDK folder goes first on purpose. Fedora/Aurora may already have its own `adb` in `/usr/bin`, and two different adb versions can fail with "adb server version doesn't match this client". Putting the SDK first makes Android Studio's copy win.

Open a new terminal and check:

```bash
adb version
which adb
```

`which adb` should print a path ending in `Android/Sdk/platform-tools/adb`.

### Let the emulator open a window (Flatpak on Wayland)

On a Wayland desktop (Aurora / Fedora default), the Flatpak only gets X11 when Wayland is missing, and the Android emulator needs X11. Without it the virtual phone crashes as soon as it starts. Run this once:

```bash
flatpak override --user --socket=x11 com.google.AndroidStudio
```

Then quit Android Studio completely and reopen it. To undo: `flatpak override --user --reset com.google.AndroidStudio`.

How to recognise it: pressing **Run** with an emulator selected does nothing, or shows "The emulator process ... has terminated". *Help → Show Log in Files* (`idea.log`) then contains `could not connect to display` and `no Qt platform plugin could be initialized`.

### Let the emulator open a window (Flatpak on Wayland)

On a Wayland desktop (Aurora / Fedora default), the Flatpak only gets X11 when Wayland is missing, and the Android emulator needs X11. Without it the virtual phone crashes as soon as it starts. Run this once:

```bash
flatpak override --user --socket=x11 com.google.AndroidStudio
```

Then quit Android Studio completely and reopen it. To undo: `flatpak override --user --reset com.google.AndroidStudio`.

How to recognise it: pressing **Run** with an emulator selected does nothing, or shows "The emulator process ... has terminated". *Help → Show Log in Files* (`idea.log`) then contains `could not connect to display` and `no Qt platform plugin could be initialized`.

---

## 2. Create the project from the template (once per project)

From the project root:

```bash
./init-mobile/android/level3/init-android.sh
```

The script:

1. Stops with an error if `sourceFilesAndroid/` already exists (it never overwrites work).
2. Copies `init-mobile/android/level3/template/` to `sourceFilesAndroid/`.
3. Links `docs/` and `AGENTS.md` from the project root into it (skips one that doesn't exist).
4. Prints the next steps.

Then:

1. In Android Studio: *File → Open* and pick `sourceFilesAndroid/`. Let Gradle sync finish (the first time downloads a lot).
2. **Set the package name.** It is the app's unique ID on every phone and in the Play Store, so choose carefully: it can't change after release. The template uses `com.setupcase.starter`; pick `com.<company>.<app>`, lowercase, no spaces or dashes (e.g. `com.undologic.fieldscan`). It appears in two places, and both must change:

   **a. The build file.** Open `sourceFilesAndroid/app/build.gradle.kts` (in Studio's Project panel: *Gradle Scripts → build.gradle.kts (Module :app)*). Change these two lines:

   ```kotlin
   namespace = "com.setupcase.starter"          // near the top, inside android { }
   applicationId = "com.setupcase.starter"      // a few lines lower, inside defaultConfig { }
   ```

   to your name, for example:

   ```kotlin
   namespace = "com.undologic.fieldscan"
   applicationId = "com.undologic.fieldscan"
   ```

   **b. The code folder.** The Kotlin code sits in folders named after the package (`app/src/main/java/com/setupcase/starter/`). Let Studio rename them, so the `package` line in every file changes too:

   1. In the Project panel, open *app → kotlin+java*. You see `com.setupcase.starter` on one line.
   2. Click the panel's **⋮** (options) menu → *Appearance* → untick **Compact Middle Packages**. Now `com`, `setupcase` and `starter` show as separate folders.
   3. Right-click `setupcase` → *Refactor → Rename*. If asked, choose **Rename package**. Type your company (e.g. `undologic`) → *Refactor*. If a *Refactoring Preview* panel opens at the bottom, click **Do Refactor**.
   4. Do the same on `starter` with your app name (e.g. `fieldscan`).

   Then click **Sync Now** in the bar at the top of the editor (or *File → Sync Project with Gradle Files*). Search the project for `setupcase.starter` (*Edit → Find → Find in Files*): it should find nothing.
3. Set the app name in `app/src/main/res/values/strings.xml`.
4. Set the minimum SDK in `app/build.gradle.kts` to the lowest Android version your test and CUSTOMER phones run, and write it down in the project docs.
5. **Find the project docs.** Android Studio opens only `sourceFilesAndroid/`, so the script links `docs/` and `AGENTS.md` from the project root into it. To see them, switch the dropdown at the top of the Project panel from **Android** to **Project**. These are links, not copies: editing or deleting a file inside `docs` changes the real one. Commit both links; the paths are relative, so they work on any Linux or Mac checkout (Windows needs symlink support turned on in git).

Template updates in SetupCase core never touch `sourceFilesAndroid/`. Bring improvements over by hand, one at a time.

---

## 2b. The boilerplate: three-tab starter

Every new app starts from the same layout: a **bottom navigation bar with three tabs**. It is Android's standard for apps with a few main screens, and it keeps slim apps slim. Rarely used things (settings, account) go behind an icon later, not into extra tabs.

The starter shows **Screen One, Screen Two, Screen Three**, each in its own colour, so you can see at a glance that the app is installed, running and responding on the phone. Each tab tap also writes a log line, so the AI can confirm it from `adb logcat`.

The template's `MainActivity.kt`:

```kotlin
package com.setupcase.starter

import android.os.Bundle
import android.util.Log
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Home
import androidx.compose.material.icons.filled.Settings
import androidx.compose.material.icons.filled.Star
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.tooling.preview.Preview

private const val TAG = "SetupCase"

data class Tab(val label: String, val icon: ImageVector, val colour: Color)

val tabs = listOf(
    Tab("One", Icons.Filled.Home, Color(0xFF1E88E5)),     // blue
    Tab("Two", Icons.Filled.Star, Color(0xFF43A047)),     // green
    Tab("Three", Icons.Filled.Settings, Color(0xFFFB8C00)) // orange
)

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        Log.d(TAG, "App started")
        setContent {
            MaterialTheme {
                AppShell()
            }
        }
    }
}

@Composable
fun AppShell() {
    var selected by rememberSaveable { mutableIntStateOf(0) }

    Scaffold(
        bottomBar = {
            NavigationBar {
                tabs.forEachIndexed { index, tab ->
                    NavigationBarItem(
                        selected = selected == index,
                        onClick = {
                            selected = index
                            Log.d(TAG, "Tab selected: ${tab.label}")
                        },
                        icon = { Icon(tab.icon, contentDescription = tab.label) },
                        label = { Text(tab.label) }
                    )
                }
            }
        }
    ) { innerPadding ->
        PlaceholderScreen(
            title = "Screen ${tabs[selected].label}",
            colour = tabs[selected].colour,
            modifier = Modifier.padding(innerPadding)
        )
    }
}

@Composable
fun PlaceholderScreen(title: String, colour: Color, modifier: Modifier = Modifier) {
    Box(
        modifier = modifier
            .fillMaxSize()
            .background(colour),
        contentAlignment = Alignment.Center
    ) {
        Text(title, color = Color.White, style = MaterialTheme.typography.headlineLarge)
    }
}

@Preview(showBackground = true)
@Composable
fun AppShellPreview() {
    MaterialTheme { AppShell() }
}
```

The template's `app/build.gradle.kts` includes the Material icons dependency: `implementation("androidx.compose.material:material-icons-core")`.

**Validate it works** (after section 4):

1. Run the app on the test phone. You should see a blue **Screen One** with three tabs at the bottom.
2. Tap each tab: the screen changes to green **Screen Two** and orange **Screen Three**.
3. In a terminal: `adb logcat -s SetupCase` shows `App started` and a line for each tab tap.

When that works, the phone, cable, adb and build are all proven, and real screens replace the placeholders one at a time.

---

## 3. Prepare the test phone (USB debugging)

On the phone:

1. *Settings → About phone* → tap **Build number** 7 times until it says you're a developer.
2. *Settings → System → Developer options* (location varies by brand).
3. Turn on **USB debugging**.
4. Optional but handy: turn on **Stay awake** (screen stays on while charging).

---

## 4. Connect the phone

### Over USB

1. Plug the phone in with a **data** cable (some cables only charge).
2. On the phone, accept **Allow USB debugging?** and tick **Always allow from this computer**.
3. Check on the laptop:

```bash
adb devices
```

You should see one line ending in `device`.

**Troubleshooting:**

- `unauthorized`: unlock the phone and accept the prompt. If it never appears, *Developer options → Revoke USB debugging authorizations*, then unplug and replug.
- `no permissions`: Linux needs udev rules for the phone. On Fedora they come with the `android-tools` package; on Aurora layer it with `rpm-ostree install android-tools` and reboot. Check this on first setup and note what worked here.
- Nothing listed: switch the phone's USB mode to *File transfer*, try another cable or port.

### Over Wi-Fi (Android 11+)

Useful once things work, or when the phone is mounted somewhere.

1. Phone and laptop on the same network.
2. *Developer options → Wireless debugging* → on → **Pair device with pairing code**.
3. On the laptop:

```bash
adb pair <ip>:<pairing-port>     # enter the 6-digit code
adb connect <ip>:<port>          # the port shown on the Wireless debugging screen
adb devices
```

### Run the app

In Android Studio, pick the phone from the device dropdown and press **Run**. Studio builds, installs and launches the app, and shows logs in *Logcat*.

---

## 5. Reach your local CakePHP from the phone

The phone can't see `name.localhost`; that name only exists on your laptop. Pick one:

- **adb reverse (simplest, works over USB and Wi-Fi debugging):**
  ```bash
  adb reverse tcp:8080 tcp:<project fallback port>
  ```
  The app then calls `http://localhost:8080` and reaches your laptop. Use the project's **fallback port**, not Traefik, because Traefik routes by domain name and the phone sends `localhost`.
- **Laptop's LAN IP + fallback port:** `http://192.168.x.x:<port>`. Works without a cable; breaks when your IP changes.
- **Tailscale:** stable name for the laptop from anywhere.

Two settings in the app make this clean:

- **API base URL per build type.** Debug builds point at your local address, release builds at the live server. Set it with `buildConfigField` in `app/build.gradle.kts`, never hard-code it in screens.
- **Cleartext HTTP in debug only.** Android blocks plain `http://` by default. Allow it only in the debug build's network security config; release stays HTTPS-only.

---

## 6. Day-to-day workflow

1. Start the CakePHP project as usual (`1-start-docker.sh`). Nothing Android-related starts.
2. Open `sourceFilesAndroid/` in Android Studio, not the project root. From the root, Studio finds no Gradle project and shows no `app` run configuration.
3. Connect the test phone (section 4) and set up `adb reverse` (section 5).
4. Build screens with Compose; use the **Preview** pane to see them without the phone.
5. **Run** on the phone to test for real, especially anything hardware.

---

## 7. Signing key (once per app)

Create the release keystore **outside the repo**, for example `~/keys/<project>/release.jks`:

```bash
keytool -genkeypair -v -keystore ~/keys/<project>/release.jks \
  -alias release -keyalg RSA -keysize 4096 -validity 10000
```

Create `sourceFilesAndroid/keystore.properties` (gitignored):

```
storeFile=/keystore/release.jks
storePassword=...
keyAlias=release
keyPassword=...
```

`/keystore/` is the path **inside the build container** (section 8 mounts `~/keys/<project>` there). Release builds are made only through `build-apk.sh`, not from Android Studio, so this path is never read on the laptop.

**Back up both the `.jks` file and the passwords** (e.g. in your password manager). Updates only install over an existing app if signed with the same key.

---

## 8. Clean release build (build-apk.sh)

Builds the signed APK from `sourceFilesAndroid/` in a throwaway container, so the result is the same on any machine. Nothing stays running.

```bash
./init-mobile/android/level3/build-apk.sh
# → init-mobile/android/level3/output/<app>-<version>.apk
```

What the script does:

1. Builds (or reuses) the toolchain image from `build/Dockerfile`: a JDK plus the Android command-line tools, with **pinned** platform and build-tools versions that match the project.
2. Runs `./gradlew assembleRelease` inside a `docker run --rm` container, with `sourceFilesAndroid/` mounted and the keystore folder mounted **read-only**.
3. Copies the signed APK into `init-mobile/android/level3/output/`.
4. Prints every Docker command before running it.

Sketch:

```bash
#!/usr/bin/env bash
set -e
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"   # level3 -> android -> init-mobile -> root
APP_DIR="$PROJECT_ROOT/sourceFilesAndroid"
KEYSTORE_DIR="$HOME/keys/<project>"
IMAGE="setupcase-android-build"

run() { echo "> $*"; "$@"; }

[ -d "$APP_DIR" ] || { echo "ERROR: $APP_DIR not found. Run init-android.sh first."; exit 1; }

run docker build -t "$IMAGE" "$SCRIPT_DIR/build"
run docker run --rm \
  -v "$APP_DIR":/project \
  -v "$KEYSTORE_DIR":/keystore:ro \
  -w /project \
  "$IMAGE" ./gradlew --no-daemon assembleRelease

mkdir -p "$SCRIPT_DIR/output"
run cp "$APP_DIR"/app/build/outputs/apk/release/*.apk "$SCRIPT_DIR/output/"
```

Keep the versions in `build/Dockerfile` in step with what Android Studio uses for the project. Docker is the source of truth for release builds.

---

## 9. Install (sideload) on a phone

With the phone connected:

```bash
adb install -r init-mobile/android/level3/output/<app>.apk
```

Without a cable: copy the APK to the phone, open it, and allow *Install unknown apps* for the file manager when asked.

---

## 10. Working with AI (Claude CLI)

**Starting Claude:** in Android Studio's Terminal tab, run `./start-claude-from-base.sh`. It starts Claude in the project root, so it loads `AGENTS.md` and the project's memory, with Remote Control on so the session also shows in the Claude phone app. Studio's Terminal is inside the Flatpak sandbox (no `docker` or `php`); the script's header has the one-time setup to run Claude on the host instead, and what that allows.

Instructions for an AI assistant doing Android work. Follow them on every task.

### Rules

- **Read this README and the feature spec first.** Build from the spec in `docs/features/` (project root); don't invent features.
- **Work in `sourceFilesAndroid/` only.** Never edit `init-mobile/android/level3/template/` for project work; template changes are a separate SetupCase core task.
- **The app stays dumb.** If logic could live in CakePHP, it goes in CakePHP. The app calls the API, does the hardware part, reports back.
- **Kotlin + Jetpack Compose only.** No XML layouts, no WebView unless the spec says so.
- **Small, previewable screens.** Every screen gets a `@Preview` so it can be checked in Android Studio without a phone.
- **No hard-coded URLs or secrets.** API base URL comes from `BuildConfig`; never touch `keystore.properties` or any `.jks` file.
- **Check the device before acting.** Run `adb devices` first. Only act if exactly one device is listed and it is the test phone. If there are several, stop and ask.
- **Never** run `adb uninstall`, clear app data, or change phone settings unless the human asks. Never factory-reset anything.
- **Hardware steps need the human.** For NFC, Bluetooth or anything physical, tell the human exactly what to do ("hold the tag on the back of the phone now"), then read the logs and report.

### Test loop

1. Build and install: `./gradlew installDebug` (from `sourceFilesAndroid/`).
2. Launch: `adb shell am start -n <package>/.MainActivity`
3. Watch logs: `adb logcat --pid=$(adb shell pidof -s <package>)`
4. Screenshot: `adb exec-out screencap -p > /tmp/screen.png`, then look at it.
5. Tap / type if needed: `adb shell input tap <x> <y>`, `adb shell input text "<text>"`
6. Read the error, fix the code, repeat.

### When stuck

- Gradle sync or build errors: report the first real error line, not the whole log.
- Device not found: check section 4 troubleshooting, then ask the human.
- Don't upgrade Gradle, the Android Gradle Plugin or SDK versions on your own. Propose it and wait.

---

## New project checklist

- [ ] Android Studio installed (Flatpak), `adb version` works in the terminal
- [ ] Flatpak X11 override set, the emulator opens (section 1)
- [ ] `init-android.sh` run, `sourceFilesAndroid/` opens in Studio
- [ ] Package name, app name and minimum SDK set
- [ ] `docs` and `AGENTS.md` show in Studio's **Project** view (section 2)
- [ ] Project root `.gitignore` entries added
- [ ] Test phone has USB debugging on, `adb devices` shows it
- [ ] Three-tab starter runs on the phone: tabs switch colours, `adb logcat -s SetupCase` shows the taps
- [ ] Phone reaches local CakePHP (`adb reverse` + fallback port), debug-only cleartext set
- [ ] API base URL set per build type
- [ ] Release keystore created outside the repo and backed up
- [ ] `build/Dockerfile` versions pinned, `build-apk.sh` produces a signed APK in `output/`
- [ ] APK sideloaded and tested on the test phone
