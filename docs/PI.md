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

> Read AGENTS.md, README.md and the next milestone in docs/ROADMAP.md. Work in your own linked worktree from origin/main. The goal is a playable, measurable baseline on Linux and Web with the pinned toolchain. Inspect open PRs for prior work.
>
> Start with one foreground read-only `local-scout`. Give it `.github/workflows/test-linux.yml`, `scripts/test.sh` and the relevant browser runner under `scripts/web-e2e/`. Ask which paths distinguish a failed launch, engine initialization and a playable session. Require concrete file and line references. Verify those references yourself.
>
> Implement the first missing startup check from the milestone in one PR. Reuse existing exports and browser tooling. Prove an intentional bad setup fails and a valid setup reaches the expected marker. Report the exact commands, toolchain versions, exit statuses and untested targets. Use an asset-free startup check and a separate original fixture for playable coverage. Leave deployment and dependency upgrades outside this task.
