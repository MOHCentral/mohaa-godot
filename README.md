# ShinMOHAA

ShinMOHAA hosts the [OpenMoHAA engine](https://github.com/MOHCentral/openmohaa) in Godot 4 through a GDExtension. The engine fork owns simulation, scripting, networking and virtual filesystem behavior. Godot supplies the window, rendering and audio integration, input and export. The goal is reliable engine behavior on desktop and in the browser, with measurable performance on both.

For the current evidence, open defects and upgrade order, see the [maintenance roadmap](docs/ROADMAP.md). For development with Pi or other agents, start with [AGENTS.md](AGENTS.md) and the [Pi handoff](docs/PI.md).

## Build and test on Linux

Use Bash, Git, Python 3, SCons, GCC/G++, Bison, Flex and zlib development headers. Install Godot **4.6.1** to match the existing Linux test and web CI workflows. CLI exports require the matching export templates. CMake 3.21 or later and Ninja are optional.

```sh
git clone --recurse-submodules https://github.com/MOHCentral/mohaa-godot.git
cd mohaa-godot
./build.sh build --platform linux
godot --headless --editor --import --path project
godot --path project
```

In an existing clone, use `git submodule update --init --recursive` to restore the pinned dependencies. The desktop build stages the extension and the companion client library in `project/bin/`. Runtime content is supplied separately. Keep game data and local configuration out of the checkout and Git.

```sh
./scripts/test-downloader-unit.sh
./build.sh test
./scripts/test-all.sh --headless-only
```

The downloader unit suite runs without a server, native extension or game data. The engine smoke commands require the compiled extension. Treat their logs as part of the result and check for the expected startup marker. The complete desktop suite also requires a display and suitable local content. Browser and multiplayer probes are under `scripts/web-e2e/` and `scripts/test-*.sh`. Read the selected runner's prerequisites first.

## Build entry points

| Command | What it does |
| --- | --- |
| `./build.sh --help` | List the available build targets and flags |
| `./build.sh build --platform linux` | Compile and stage development libraries |
| `./build.sh package --platform linux --release` | Compile, export and archive a desktop release under `dist/` |
| `cmake --list-presets=all` | Show optional CMake orchestration presets |
| `cmake --preset linux-debug` then `cmake --build --preset linux-debug-engine` | Run the shell build from CMake through Ninja |
| `./build.sh web-full` | Build, export and patch the browser bundle under `web/` |

CMake delegates to the shell scripts, which invoke SCons for the engine and the Godot CLI for exports.

| Target | Build path | Current evidence |
| --- | --- | --- |
| Linux x86-64 | Native Bash build | Debug library build and Godot 4.6.1 extension registration verified in December 2026 |
| Windows x86-64 | MinGW-w64 from Linux or MSYS2 MINGW64 for the shell path. Separate MSVC CI lane. | Build definitions present. Current package and runtime need validation. |
| macOS x86-64 / arm64 | Native build or Linux with `OSXCROSS_ROOT` and the matching SDK | Build definitions present. Current package and runtime need validation. |
| Web | Full Bash pipeline with Godot 4.6.1 and Emscripten 4.0.11 | Pinned threaded debug export built locally and reached engine initialization in Chromium with an asset-free smoke test. |
| Android / iOS | Android CI build definition and mobile scaffolding | Experimental. End-to-end exports and runtime require validation. |

## Browser development

Load the Emscripten 4.0.11 SDK or point `EMSDK_DIR` at the SDK directory. The shell defaults to `~/emsdk`. The Web preset uses GL Compatibility, GDExtension support and threads. Serve through a host configured for cross-origin isolation and correct Wasm MIME types. Multiplayer also needs the WebSocket relay. [Godot 4.6 web export guide](https://docs.godotengine.org/en/4.6/tutorials/export/exporting_for_web.html)

Use `web/` as the full pipeline's export path. Several older packaging and deployment entry points expect `dist/web/<variant>/`. The Docker Compose asset bind is commented out. Check the export path and local hosting configuration before testing a container. `./build.sh deploy` can push and publish, so use the build and test commands for local development.

## Source map

| Path | Ownership |
| --- | --- |
| `openmohaa/` | Pinned Godot-oriented engine fork. Native integration lives under `code/godot/`. |
| `godot-cpp/` | Pinned Godot bindings |
| `project/` | Godot scenes, GDScript, downloader, cache, session handling and export presets |
| `scripts/web_assets/` | Generated JavaScript patcher, injected JavaScript and HTML templates |
| `scripts/web-e2e/` | Playwright browser probes |
| `relay/`, `docker/` | WebSocket-to-UDP relay and web hosting |
| `.github/workflows/` | Build, test, release and production web automation |

## Licence

See [LICENSE](LICENSE) for the repository's GPL terms. Retail game data is separate from this repository. ShinMOHAA is a community project unaffiliated with Electronic Arts.
