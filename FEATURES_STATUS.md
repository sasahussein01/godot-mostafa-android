# Features Status
Statuses: Completed, In Progress, Planned, Blocked, Needs Testing.
"Completed" is used only for things implemented and proven by a CI build or run. Nothing is compiled yet at the time of writing, so everything coded is Needs Testing.

| Feature | Status | Notes |
|---|---|---|
| Source analysis / architecture report (Phase 1) | Completed | ENGINE_ARCHITECTURE.md |
| Unity Dark editor colour preset (default) | Needs Testing | coded, not yet compiled |
| Touch-friendly spacing on touchscreens | Needs Testing | coded, not yet compiled |
| Mobile-first project defaults (Mobile renderer, ETC2/ASTC, 2x MSAA, soft shadows, physics steps) | Needs Testing | coded |
| rendering/quality/mobile_preset Custom/Low/Medium/High | Needs Testing | coded |
| Android export templates build | In Progress | CI run by build agent |
| Android editor APK build (run on phone) | In Progress | workflow android_editor_mostafa.yml, branch dev |
| Full quality tiers Very Low..Ultra | Planned | Phase 3 |
| Device capability detection + auto preset | Planned | Phase 3 |
| Performance overlay / profiler additions | Planned | Phase 3 |
| Bottom toolbar, mobile inspector, workspaces | Planned | Phase 2 |
| Terrain, vegetation | Planned | Phase 4 (module needed) |
| Material editor, shader graph | Already in Godot, unchanged | Phase 4 improvements planned |
| SSAO, SSR, SDFGI, volumetric fog, TAA on phone | Blocked | not in Mobile renderer; renderer-level work |
| World streaming, behaviour trees, weather | Planned | Phases 5-6 |
| Plugin manager upgrades, visual scripting | Planned | Phase 7 |
