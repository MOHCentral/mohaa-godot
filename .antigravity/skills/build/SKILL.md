---
name: build-mohaa
description: Build and validate the ShinMOHAA desktop or browser integration from a linked worktree.
---

# Build ShinMOHAA

Read the repository's [work instructions](../../../AGENTS.md) and [build guide](../../../README.md). Check both submodule pins, the current Godot version and matching templates before exporting.

- Linux engine libraries: `./build.sh build --platform linux`
- Linux release package: `./build.sh package --platform linux --release`
- Web export: `./build.sh web-full` with Godot 4.6.1 and Emscripten 4.0.11
- Downloader tests: `./scripts/test-downloader-unit.sh`
- Linux engine smoke: `./build.sh test`

Report the target, variant, artifact path and runtime checks actually performed. Read the [roadmap](../../../docs/ROADMAP.md) when an entry point or deployment path disagrees with the output.
