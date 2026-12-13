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

## Implementation order

| Priority | Change | Acceptance |
| --- | --- | --- |
| 1 | Make Linux smoke reliable and reconcile the web pipeline. Linux CI swallows failed exit codes and accepts a missing init marker. Three web orchestration callers pass `--build-only` where the script expects `--no-export`. The full web build writes `web/` and packaging, Docker and deployment use other paths. The patchers warn and return success for missing inputs. | A deliberate setup error fails the check. Linux reports real readiness. Build, serve and package resolve the same browser artifact. Pinned Web output has the required patch markers and runs a browser smoke on PRs without publishing. |
| 2 | Make download/install state consistent. Failed cache installs can still be reported as successful. A single-map search resets its counter before retries, and pending timers can outlive an explicit Disconnect. Cache writes target the final path and assume any pre-existing same-name file is usable. | Local HTTP fixtures verify a good download, rejection, retry exhaustion, cancellation, failed install, warm reuse and safe session cleanup. User-owned files survive each failure. Check browser CORS and storage quota with controlled fixtures. |
| 3 | Agree which downloader owns each decision. The current GDScript autoload and upstream engine now overlap. Compare upstream manifest parsing, fallback, VFS restart and cancellation against the fork. Retain Godot UI and browser-specific I/O where needed. | One state machine owns completion, cancellation and reconnect per platform. Compare the upstream implementation on the pinned reference before choosing a port or replacement. |
| 4 | Build the compatibility suite around the host boundaries. Cover startup errors, input retention, input-to-tick mapping, save/load round trips, client connection, map transitions, audio latency, VFS ordering and resize/fullscreen using original fixtures. Add small rendering and HUD probes. | Run the same fixture and input sequence on native OpenMoHAA, Godot Linux and Godot Web. Record matching outputs, known differences and evidence for regressions. |
| 5 | Profile and optimize the release build. Start with render and script timings, synchronous package hashing and copies, JS bridge polling, automatic screenshot readback and entity update costs. Inspect renderer work, frame pacing and relay timing before changing architecture or defaults. | Capture identical scenarios before and after each change and show an improvement in frame time, stall count, load time or memory for the target platform. Preserve correctness and feature coverage. |
| 6 | Upgrade one dependency at a time. Consolidate build entry points before upgrading Godot, its matching export templates, godot-cpp and the Emscripten toolchain. Audit the engine fork against current upstream before importing changes. | Linux and browser gates pass on the old and proposed configurations. Compare Windows and macOS packages before promoting a new baseline. |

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
