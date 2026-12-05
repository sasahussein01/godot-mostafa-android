# Build
CI only (no local toolchain needed): GitHub Actions.
- Export templates: .github/workflows/android_templates_mostafa.yml (artifact godot-android-templates-arm64).
- Editor APK for phones: .github/workflows/android_editor_mostafa.yml on branch dev (artifact godot-android-editor-arm64).
Local: install SCons, JDK 17, Android SDK 36, NDK 29.0.14206865, then `python misc/scripts/install_swappy_android.py`, `scons platform=android target=editor arch=arm64 production=yes`, `cd platform/android/java && ./gradlew generateGodotEditor`.
