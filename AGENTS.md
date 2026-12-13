# Working on ShinMOHAA

Read [README.md](README.md) for current build commands and [docs/ROADMAP.md](docs/ROADMAP.md) for the audit and priorities. Keep fixes scoped to one observable behavior and record the exact checks you ran.

- Follow the workstation worktree policy when it applies. Keep changes in the task's linked worktree and open a PR against `main`.
- Initialize the pinned `openmohaa` and `godot-cpp` submodules for native and web builds. A parent-repo PR that changes a submodule pin needs a reachable commit in the corresponding fork and independent verification of the new pin.
- Verify against Godot 4.6.1 and Emscripten 4.0.11 for changes to the current web baseline. Record the Godot version for GDScript tests. Upgrade pins in explicit PRs with re-run checks.
- Review the owning path first. Use `project/` for Godot scripts, `openmohaa/code/godot/` for the native bridge, `scripts/web_assets/` for browser startup, and `relay/` for transport.
- Run `./scripts/test-downloader-unit.sh` after changing downloader, cache, session or their autoload lifecycles. Engine work needs the narrowest matching native smoke or runtime test. Web work needs a patched export and browser evidence when available.
- Use synthetic fixtures or original project-owned content for shareable tests and captures. Keep credentials, game data, profiles and generated artifacts out of commits and PR attachments.
- Separate production publishing from validation. `./build.sh deploy` and merges that trigger the production web workflow can publish externally.

## Delegation

Delegate bounded read-only scouting or independent review when it fits the task. Give each worker an owning path, an explicit question and an evidence limit. For edits, use a separate worktree and assign one writer per file area. The parent verifies results and owns the final diff, test report and PR. Use the [Pi handoff](docs/PI.md) for a tested local scout workflow.
