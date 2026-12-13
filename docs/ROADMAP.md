# Maintenance audit and roadmap

The 13 December 2026 audit started at `mohaa-godot@1f6d10e` with engine fork `e9cf5cc` and godot-cpp `60b5a41`. Preserve the engine/host boundary. Keep simulation, scripting, VFS and native protocol behavior in the engine, with Godot handling rendering, audio, input, scenes and exports. Use upstream OpenMoHAA as the technical reference and original or synthetic fixtures to exercise both hosts.

## Verified baseline

| Check | Result |
| --- | --- |
| `git submodule update --init --depth 1 --jobs 2` | Both pinned revisions checked out |
| `taskset -c 0-11 ./build.sh build --platform linux` | Built and staged both Linux x86-64 debug libraries |
| Godot 4.6.1 headless registration probe | `GDExtensionManager.load_extension` returned 0 and `ClassDB.class_exists("MoHAARunner")` returned true |
| `./scripts/test-downloader-unit.sh` on the startup-fix branch | 45 assertions passed on both 4.6.1 and 4.7.2. The new GitHub PR check passed. |
| `./scripts/test-downloader-unit.sh` with checksum rejection | Three assertions reproduced the mismatch before the fix. Afterward, 55 passed on both Godot versions and the GitHub check passed. |
| `./build.sh web-full` with Godot 4.6.1 and Emscripten 4.0.11 | Debug export produced the pack and Wasm modules. Godot logged an unrecognized splash UID and the patcher skipped two marker matches. |
| Headless Chromium 159 with an isolated local HTTP server | Launcher and cross-origin isolation passed. All Wasm modules and the pack returned HTTP 200. The native engine reached initialization and stopped at missing game data in this asset-free run. |
| `cmake --list-presets=all` and `bash -n` on tracked shell scripts | Presets listed and syntax checks passed |
| Playable Linux session, browser FPS, other desktop exports | Pending compatible fixtures, startup checks and measurements |

The starting tree reproduced four GDScript type-inference errors and a runner-less message-queue exhaustion crash on both tested Godot versions. The runner lookup deferred itself again in the same idle cycle. The new test gate requires an explicit suite completion marker, a clean process exit and no script errors. [PR #116](https://github.com/MOHCentral/mohaa-godot/pull/116), [Godot deferred-call behavior](https://docs.godotengine.org/en/stable/classes/class_object.html#class-object-method-call-deferred)

A queued download with a provided checksum now has a tested rejection path before it can reach the cache or install directory. [PR #118](https://github.com/MOHCentral/mohaa-godot/pull/118)

The web workflow builds on pushes to main and may deploy to production. Its test coverage is currently artifact existence, and it publishes a debug export. The latest historical main-branch web run returned during intake was a manual run from March on an older commit. [Build Web run](https://github.com/MOHCentral/mohaa-godot/actions/runs/23174594590)

## Next milestone: playable desktop and web baseline

Stay on the pinned engine and Godot toolchain for the first milestone. A clean checkout should build the Linux and Web debug targets, launch both and report a readiness marker a test can trust. Use one small original fixture for an interactive session and compare its behavior with native OpenMoHAA. Record CPU/GPU, toolchain, commit IDs and the expected differences.

1. **Startup checks.** Replace Linux CI's false-positive smoke result. Turn the local Chromium startup probe into a repeatable, asset-free check that serves the existing patched export with isolation headers, verifies key artifacts and distinguishes extension initialization from a playable session. Exercise the failure path by removing a required artifact.
2. **One playable scenario.** Add or identify a redistributable original fixture used by native OpenMoHAA, Godot Linux and Godot Web. Record the same sequence from boot through active input, pause/resume, one scene or map transition, and clean exit. Include a basic audio check. Start with Linux and Chromium, then repeat on Firefox. Capture the first point of divergence and fix it in the layer that owns it.
3. **Release measurements.** Record startup and transition times, p95/p99 frame times and counts of long frames on recorded hardware. Compare debug and release with the same sequence. Fix the largest measured regression first. Track Windows and macOS package boot as the next desktop coverage additions.

A completed milestone has repeatable commands, clean functional checks on both priority platforms and a saved first performance baseline. Give each follow-up PR one observable change so its impact can be measured against that baseline.

## Work after the baseline

| Area | Direction | Acceptance |
| --- | --- | --- |
| Technical compatibility | Extend the common fixture checks to tick/input behavior, save and load, client connection, VFS ordering, audio timing, resize/fullscreen and rendering. | Record matching outputs and specific differences across the reference and Godot hosts. Prioritize differences seen during the playable scenario. |
| Build and packaging | Reconcile `--build-only` callers with `--no-export`, consolidate `web/` and `dist/web/<variant>/` consumers, and enforce the required patch markers. Keep browser validation separate from publishing. | Build, serve and package resolve the same artifact. Broken setup fails with a useful error. Release candidates pass startup on Linux, Windows, macOS and the supported browsers. |
| Performance | Use the same trace to investigate render and script timings, automatic screenshot readback, JS bridge polling, entity updates and relay timing. | Compare frame time, stalls, load time and memory before and after each change. |
| Multiplayer downloads | Compare upstream and the Godot implementation before expanding download or cache ownership. Fix failure reporting, bounded retries, cancellation and safe cleanup as separate regressions. | Synthetic HTTP fixtures exercise success, cancellation, retry exhaustion, failed install and warm-cache reuse. User-owned files survive each failure. |
| Toolchain and upstream | Audit the engine fork against upstream. Evaluate Godot 4.8 with matching export templates, bindings and Emscripten in a separate experiment. | Verify compatibility and performance against the pinned baseline before promoting any upgrade. |

The upstream commit checked during intake is `0c10cbf`. It merged a native `pr_downloads` implementation with MOH-DB Fast-DL fallback in September 2026. Godot 4.8 is an upgrade candidate. The current browser path depends on patched generated loaders and threaded side modules, so a version or threading change needs a new export and browser check. [OpenMoHAA PR #120](https://github.com/MOHCentral/openmohaa/pull/120), [Godot 4.8 release](https://github.com/godotengine/godot/releases/tag/4.8-stable), [Godot web export requirements](https://docs.godotengine.org/en/4.6/tutorials/export/exporting_for_web.html)

### Performance acceptance

Use a fixed original test scene, a recorded input sequence, and a local fixture server. Record device, OS, GPU and driver, browser, viewport, frame cap, build variant and commit IDs. Measure cold start and warm start separately. Use hardware acceleration for graphics comparisons and use a headless runner for functional checks.

| Workload | Record |
| --- | --- |
| Fresh launch and reload | Time to first frame, time to interactive, peak memory and bytes transferred |
| Steady movement in a loaded scene | Frame-time p50, p95 and p99 and counts above 33 ms and 50 ms |
| Join, rotation and download | Time to readiness, canceled work, widest frame stall and memory before and after warm-cache runs |
| Input, audio and network | Input-to-frame latency, audio discontinuities and connection/relay timing |

Start with a 60 Hz target, about 16.7 ms per frame. Set hardware-specific thresholds after collecting representative runs on a Linux desktop and Chromium and Firefox. Add mobile or lower-powered devices before claiming those as supported performance targets. Averages alone hide periodic stalls.

### Follow-up review

- `project/Main.gd` connects startup signals after adding the runner. The pinned runner initializes in `_ready()`. Check that launch-time errors reach the host, then wire handlers before tree entry. Make the automatic PNG capture and per-frame JS polling opt-in for diagnostics. The closed FPS proposal covers some of the polling work. [PR #114](https://github.com/MOHCentral/mohaa-godot/pull/114)
- Compare debug and release Web output before changing publication defaults. Measure compressed transfer and first-load time, and explore a custom export HTML shell for the authored boot UI before adding more generated-code patches.
- Audit the deployment, relay and release paths after the browser smoke can run locally. Keep the PR gate build-only and require explicit production promotion.
