# Local Android export setup (no GitHub Actions)

Status: proven working on 2026-12-06 in a Linux sandbox. A minimal Godot project was
exported to a signed arm64 debug APK (26 MB) with this setup.

CI is not used. GitHub Actions on this account currently refuses to start jobs
("recent account payments have failed"), so every build here is a local export.

## What has to be installed

| Piece | Path in the sandbox | Where it comes from |
|---|---|---|
| Godot editor (Linux x86_64) | `/downloads/godotbin/Godot_v4.8-rc2_linux.x86_64` | `https://github.com/godotengine/godot-builds/releases/download/4.8-rc2/Godot_v4.8-rc2_linux.x86_64.zip` |
| Android export templates (ours, patched engine) | `~/.local/share/godot/export_templates/4.8.rc2/` | CI artifact `godot-android-templates-arm64` (run 47556356856): `android_debug.apk` (29.5 MB), `android_release.apk` (25.5 MB) |
| Android SDK | `~/android-sdk/` | Google, see commands below |
| JDK 17 | `~/jdk17/` | Adoptium Temurin 17 |
| Debug keystore | `~/.local/share/godot/keystores/debug.keystore` | created locally with keytool |

Editor version string is `4.8.rc2.official.5ba7e0ac4`. The export template folder name must
match it exactly (`4.8.rc2`). Our templates were built from the patched tree (their own
version string is `4.8.rc.mostafa`); the editor accepts them in the `4.8.rc2` folder and the
APK then carries the patched engine (mobile defaults, quality presets, branding).

## Reproduce from an empty sandbox

```bash
export HOME=/home/sandbox
mkdir -p /downloads/godotbin && cd /downloads/godotbin
curl -sL -o g.zip https://github.com/godotengine/godot-builds/releases/download/4.8-rc2/Godot_v4.8-rc2_linux.x86_64.zip
unzip -o -q g.zip && chmod +x Godot_v4.8-rc2_linux.x86_64

# export templates (ours): download artifact from the repo, or rebuild with the CI workflow
mkdir -p ~/.local/share/godot/export_templates/4.8.rc2
cp android_debug.apk android_release.apk ~/.local/share/godot/export_templates/4.8.rc2/
printf '4.8.rc2.official.5ba7e0ac4\n' > ~/.local/share/godot/export_templates/4.8.rc2/version.txt

# Android SDK pieces
cd /downloads
curl -sL -o bt.zip  https://dl.google.com/android/repository/build-tools_r36.1_linux.zip
curl -sL -o p36.zip https://dl.google.com/android/repository/platform-36_r02.zip
curl -sL -o clt.zip https://dl.google.com/android/repository/commandlinetools-linux-9862592_latest.zip
curl -sL -o pt.zip  https://dl.google.com/android/repository/platform-tools-latest-linux.zip
mkdir -p ~/android-sdk/build-tools ~/android-sdk/platforms ~/android-sdk/cmdline-tools
unzip -q -o bt.zip -d btx && cp -r btx/*/ ~/android-sdk/build-tools/36.1.0
unzip -q -o p36.zip -d p36x && cp -r p36x/*/ ~/android-sdk/platforms/android-36
unzip -q -o clt.zip -d cltx && cp -r cltx/cmdline-tools ~/android-sdk/cmdline-tools/latest
unzip -q -o pt.zip -d ~/android-sdk/

# JDK 17
curl -sL -o jdk17.tgz "https://api.adoptium.net/v3/binary/latest/17/ga/linux/x64/jdk/hotspot/normal/eclipse?project=jdk"
mkdir -p ~/jdk17 && tar xzf jdk17.tgz -C ~/jdk17 --strip-components=1

# debug keystore (standard Android debug key, password "android")
mkdir -p ~/.local/share/godot/keystores
~/jdk17/bin/keytool -keyalg RSA -genkeypair -alias androiddebugkey -keypass android \
  -keystore ~/.local/share/godot/keystores/debug.keystore -storepass android \
  -dname "CN=Android Debug,O=Android,C=US" -validity 9999 -deststoretype pkcs12

# create editor settings once, then set the four keys
./godotbin/Godot_v4.8-rc2_linux.x86_64 --headless --editor --quit
```

Editor settings file: `~/.config/godot/editor_settings-4.8.tres`, keys to set:

```
export/android/android_sdk_path = "/home/sandbox/android-sdk"
export/android/java_sdk_path = "/home/sandbox/jdk17"
export/android/debug_keystore = "/home/sandbox/.local/share/godot/keystores/debug.keystore"
export/android/debug_keystore_pass = "android"
```

## Export

```bash
G=/downloads/godotbin/Godot_v4.8-rc2_linux.x86_64
$G --headless --path /downloads/skeleton --import                 # first run: imports assets
$G --headless --path /downloads/skeleton --export-debug "Android" /downloads/skeleton/build/template.apk
```

Export takes about 7 seconds. The debug APK is signed with the debug keystore, is installable
on any phone, and is debuggable. `--export-release` needs a release keystore configured in the
preset (`keystore/release`, `keystore/release_user`, `keystore/release_password`); until then
use `--export-debug`.

## Verify what was built (do this, do not assume)

```bash
B=~/android-sdk/build-tools/36.1.0
$B/apksigner verify --print-certs build/template.apk        # expects CN=Android Debug
$B/aapt2 dump badging build/template.apk | head -5          # package name, minSdk 24, targetSdk 36
unzip -l build/template.apk | grep lib/arm64                # lib/arm64-v8a/libgodot_android.so
sha256sum build/template.apk
```

## Things that will stop an export (all seen and fixed)

1. `ETC2/ASTC texture compression is required for Android export` - put
   `textures/vram_compression/import_etc2_astc=true` under `[rendering]` in `project.godot`.
2. `Debug keystore not configured` - the keystore file in editor settings must exist.
3. `Invalid Java SDK setup` - `export/android/java_sdk_path` must point at a JDK 17.
4. `Unable to find Android SDK package 'platform-tools' / 'platforms/android-36' / 'cmdline-tools/latest'`
   - those three folders must exist under the SDK path.
5. `Unable to find Android SDK build-tools' apksigner` - build-tools version folder under
   `~/android-sdk/build-tools/`.
6. `cannot connect to daemon at tcp:5037` - harmless adb noise during export, ignore it.

## What this cannot prove

There is no phone and no emulator in this sandbox. A successful export proves the project
compiles, packages, signs and contains the right manifest and libraries. It does not prove
the game launches or runs at a good frame rate. That needs a device or the user's phone.

aapt2 may warn that `mipmap/themed_icon` is missing when no monochrome launcher icon is set.
It does not block install; set `launcher_icons/adaptive_monochrome_432x432` to silence it.

## Skeleton

`samples/minimal-android/` in this repo (also `/downloads/skeleton` in the sandbox) is a
working portrait mobile project: mobile renderer, 3D cube, touch UI, one export preset
(`dev.mostafa.gametemplate`, arm64, signed). Copy it and build a real game on top.
