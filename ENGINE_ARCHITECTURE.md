# Engine Architecture (Phase 1 report)

Base: Godot Engine 4.8-rc2 (version.py: 4.8.0 "rc.mostafa"), MIT license. Repo: sasahussein01/godot-mostafa-android.
Source: ~6,800 C++/header files, 70 third-party libraries, SCons build system, Android via Gradle + NDK 29, minSdk 24, targetSdk 36.

## Layers
- core/: Object/Variant, resources, IO, math, threading, undo/redo.
- servers/: RenderingServer, PhysicsServer2D/3D, AudioServer, NavigationServer, TextServer, DisplayServer. Scene code only talks to servers.
- scene/: Node tree, 2D/3D nodes, GUI Controls, animation, resources (materials, meshes, themes).
- editor/: the editor is a program built from the same Node/Control classes. Docks, inspector, theme manager, 3D/2D viewports, import, export, debugger.
- modules/: optional C++ modules (GDScript, C# (mono), glTF, FBX, Jolt physics, lightmapper_rd, navigation, visual_shader, OpenXR, etc).
- platform/android/: Java/Kotlin host, JNI, Vulkan/GLES context, export plugin, Android editor (platform/android/java/editor).
- drivers/: Vulkan, D3D12, Metal, GLES3, audio drivers.

## Rendering
Three renderers: Forward+ (desktop Vulkan/D3D12/Metal), Mobile (RenderingDevice forward renderer, Vulkan/Metal/D3D12 on phones), Compatibility (OpenGL ES 3).
Code: servers/rendering/renderer_rd/forward_clustered (Forward+), forward_mobile (Mobile), drivers/gles3 (Compatibility).
Mobile renderer in source: no SSAO/SSIL/SSR/SDFGI (render_forward_mobile.cpp notes ssr/sss as not supported). It has PBR, directional/omni/spot shadows, glow, tonemapping, adjustments, fog, lightmaps, reflection probes, MSAA, FSR1 scaling.
## Editor features already present
3D viewport with gizmos, multi-select, snapping, local/global, wireframe/overdraw, camera preview; docks with flexible layout (editor_dock_manager); inspector with search/favourites/copy-paste/multi-edit; material and shader editors, VisualShader (modules/visual_shader); particles editors; animation editor and AnimationTree state machine; LightmapGI baking (modules/lightmapper_rd); navigation mesh baking; import for glTF/GLB, FBX (ufbx), OBJ, PNG/JPG/WebP/HDR/EXR/SVG, WAV/OGG/MP3; export for Android/Windows/Linux/Web/macOS/iOS; EditorPlugin extension system and AssetLib; GDScript, C#, code editor with highlighting/completion/folding/breakpoints/debugger/remote scene tree/profiler.
## Missing or weak for the spec (needs new work)
Terrain editor (no terrain in core; needs module or plugin such as Terrain3D, MIT), vegetation painting (MultiMesh exists, no painter), behaviour trees (no), volumetric clouds / weather / day-night (no built-in; sky shaders exist), World streaming / world partition (no), Performance profiler exists (Monitors, Profiler) but no mobile quality auto-detect, game UI designer is the normal Control editor (no device-size preview presets beyond window size), plugin manager exists (Project Settings > Plugins) but no permissions/compat metadata, Vehicle physics (VehicleBody3D exists), soft bodies (SoftBody3D exists in Jolt).
## What the phone cannot do (hard limits)
SSAO, SSR, SSIL, SDFGI, VoxelGI realtime, volumetric fog and TAA are Forward+ only. Porting them to the Mobile renderer is possible in principle but is a renderer-level project with real GPU cost on tile-based phone GPUs; it is not promised here.
## Safe change plan
All changes are additive: new theme preset, project defaults with .mobile overrides, new settings. No features removed. Every phase: build in CI, record result in FEATURES_STATUS.md.
