# Continue in Pi

Use the local model for bounded read-only tasks first. Keep architecture, edits and acceptance with the parent session.

## Workstation check

On 13 December 2026, Pi 1.10.0, `pi-subagents` 0.90.0 and the existing `ollama/qwen-local:latest` configuration worked together. A foreground `local-scout` child read a 12-line excerpt and identified the CMake project and line correctly. Start with one child so the model is loaded once and the assignment stays reviewable.

```sh
ollama list
pi --offline --no-approve --no-extensions --no-mcp --no-skills \
  --no-context-files --no-session --no-tools \
  --model ollama/qwen-local:latest -p 'Reply with exactly: LOCAL_OK'
```

On another machine, configure the Ollama provider in `~/.pi/agent/models.json` and install `pi-subagents`. Use an already downloaded tool-capable model. The local scout definition belongs in `~/.pi/agent/agents/local-scout.md`. [Ollama Pi setup](https://docs.ollama.com/integrations/pi), [pi-subagents agent definitions](https://github.com/nicobailon/pi-subagents/blob/main/docs/agents.md)

```md
---
name: local-scout
description: Read a small set of repository files and cite evidence
model: ollama/qwen-local:latest
thinking: "off"
tools: read, grep, find, ls
inheritProjectContext: true
inheritSkills: false
async: false
allowNestedSubagents: false
---

Read only the paths assigned by the parent. Return file paths, lines and
symbols. Keep architecture decisions and edits with the parent.
```

Start Pi from the task worktree with `pi --model ollama/qwen-local:latest` or your preferred parent model. The child uses the provider and model set in its own definition. For setup verification, ask it to delegate one foreground read-only task that quotes the CMake project declaration.

## Continuation prompt

> Read AGENTS.md, README.md and docs/ROADMAP.md. Work in your own linked worktree from origin/main. Confirm whether the downloader startup and asset-free PR check are present. If they are absent, check the open PR before duplicating the work.
>
> Start with one foreground read-only `local-scout` task. Ask it to read the downloader queue completion, retry and disconnect paths and report where failed installs or canceled reconnect timers can still be treated as complete. Limit the answer to file paths, line numbers and concrete behavior. Verify its citations yourself.
>
> Compare the design of OpenMoHAA PR #120 with the Godot downloader before extending either one. Then take one small change from the roadmap that is still open. Prefer a regression you can reproduce with a synthetic fixture. Run the failing case before the change, rerun the existing suite after, and report the exact commands, counts and unchecked platforms. Use the pinned toolchain for baseline tests. If dependencies block the test, record the error and continue with independent checks. Keep the change ready for review and leave publishing to the parent.
