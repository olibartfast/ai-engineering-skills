# Cross-Harness Subagent Mapping

Dated snapshot (**December 2026**) mapping `launch-subagents` concepts across **OpenCode V2**,
**Claude Code**, and **OpenAI Codex**. Harness flags, frontmatter schemas, and defaults evolve
rapidly — verify against your installed harness version and official docs before relying on
version-sensitive fields.

## Contents

- Quick comparison matrix
- OpenCode V2
- Claude Code
- OpenAI Codex
- Fallback when no native subagent tool exists

## Quick comparison matrix

| Capability | OpenCode V2 | Claude Code | OpenAI Codex |
| --- | --- | --- | --- |
| **Built-in subagent roles** | `general` (broad tools, cannot spawn subagents), `explore` (read-only search/read), plus custom/configured agents | `Explore` (fast read/search; skips `CLAUDE.md` & git snapshot), `Plan` (read/search), `general-purpose` (full tools) | `default` (general), `worker` (execution/fixes), `explorer` (read-heavy) |
| **Custom agent location** | `.opencode/agents/<name>.md`, `~/.config/opencode/agents/<name>.md`, or `agents` in `opencode.json(c)` | `.claude/agents/*.md`, `~/.claude/agents/*.md`, managed/plugin `agents/`, or `--agents` CLI JSON | `.codex/agents/*.toml` or `~/.codex/agents/*.toml` (plus `[agents]` in `config.toml`) |
| **Execution model** | Always runs in background via `subagent` tool; returns `sessionID` immediately; parent notified on idle | Interactive sessions default to background (completion notification in later turn); foreground waiting requires fork mode off or `CLAUDE_CODE_DISABLE_BACKGROUND_TASKS=1` | Parallel spawned agent threads; parent collects results into consolidated response; `/subagents` inspects threads in CLI |
| **Context inheritance** | Fresh child session context (project instructions/skills still load) | Fresh context by default (with `CLAUDE.md` unless `omitClaudeMd: true` or `Explore`/`Plan`); **forks** (`/subtask` or fork mode) inherit full conversation and prompt cache | Fresh thread context with `developer_instructions` and delegated task prompt; inherits parent skills unless disabled |
| **Resuming a child** | Call `subagent` with the returned `sessionID` (joins active run or resumes finished child) | `SendMessage` addressed by agent ID or name; capped `maxTurns` runs return partial output and can be resumed | Ask Codex to steer/follow up on a running or completed subagent thread |
| **Permission enforcement** | **Fine-grained, per-agent:** ordered `permissions` list (`action`, `resource`, `effect`); **last matching rule wins** | **Tool-level + session rules:** `tools`/`disallowedTools` + `permissionMode` + `PreToolUse` hooks; session `permissions.deny` **outranks** `allow` | **Parent-inherited sandbox:** custom agents inherit parent `sandbox_mode`, `approval_policy`, `model_provider`, `mcp_servers`; prose read-only rules are **advisory** (feature flags can disable `shell_tool`, etc.) |
| **Step / turn ceiling** | `steps` (removes tools on final step and asks for summary) | `maxTurns` (per invocation; marks output partial when hit) | No documented per-agent turn cap; parent enforces termination |
| **Worktree isolation** | `git worktree` or built-in worktree tools (`worktree_create`, `worktree_list`, `worktree_remove`) | `isolation: worktree` on Agent call or agent frontmatter (**note:** defaults to branching from the repo's default branch, not parent `HEAD`, unless configured) | Explicit `git worktree` managed by parent/workflow |
| **Concurrency & depth** | Parent `subagent` permission controls allowed targets; `general` cannot spawn nested subagents | RAM-based cap (32 or 64; override via `CLAUDE_CODE_MAX_CONCURRENT_SUBAGENTS`); depth-limited; forks cannot spawn forks | `agents.max_concurrent_threads_per_session` in `config.toml` |
| **Model routing** | `model: provider/model#variant` in agent config (any configured cloud or local provider), or inherit parent | `model:` alias/ID/`inherit` + `effort:` in frontmatter or invocation; `CLAUDE_CODE_SUBAGENT_MODEL` env override | `model` and `model_reasoning_effort` in custom agent TOML, `[agents]` defaults, or explicit spawn request |

## OpenCode V2

Primary docs: <https://opencode.ai/docs/agents/>

Key operational rules when launching subagents in OpenCode:

- **Background-first:** calling the `subagent` tool always starts the child in the background and
  returns a `sessionID` immediately. The parent receives a completion notification when the child
  goes idle (including after follow-up turns). Never sleep or poll while waiting.
- **Follow-up via `sessionID`:** pass the returned `sessionID` to continue a finished child or
  steer a running one without re-sending its full context.
- **V2 agent configuration:** prefer V2 fields (`mode: subagent`, `model: provider/model#variant`,
  `steps`, and ordered `permissions` rules using `action: shell | edit | read | glob | grep |
  webfetch | websearch | subagent | skill`). Do not use deprecated V1 top-level fields
  (`permission`, `tools`, `disable`, `maxSteps`) in new configs.
- **Last match wins:** put broad catch-all deny rules first and narrow allow rules after them.
- **Parent controls allowed subagents:** the parent's `subagent` permission governs which child
  agent IDs it may launch; each child executes under its own configured permissions.
- **Worktrees:** create isolated worktrees with OpenCode's worktree tools or `git worktree add`,
  pass the explicit worktree path in the child prompt, verify and integrate in the parent, and
  remove temporary worktrees when finished.

Minimal OpenCode V2 read-only reviewer example (`.opencode/agents/reviewer.md`):

```markdown
---
description: Reviews changes for correctness, regressions, and missing tests
mode: subagent
steps: 10
permissions:
  - action: edit
    resource: "*"
    effect: deny
  - action: shell
    resource: "*"
    effect: deny
---

Review the scoped changes. Report findings in severity order with exact file and line references.
```

## Claude Code

Primary docs: <https://code.claude.com/docs/en/sub-agents>

Key operational rules when launching subagents in Claude Code:

- **Fresh vs. forked context:**
  - Standard subagents (`Explore`, `Plan`, `general-purpose`, or custom `.claude/agents/*.md`)
    start with a fresh context window. Note that `Explore` and `Plan` skip `CLAUDE.md` and the
    git status snapshot by default — restate essential repo rules in the delegation prompt when
    they matter.
  - **Forked subagents** (`/subtask` or fork mode) inherit the parent conversation and share its
    prompt cache, keeping exploratory tool calls out of the main thread while returning only the
    final answer. Forks cannot spawn further forks.
- **Worktree base branch caveat:** `isolation: worktree` gives the subagent a temporary git
  worktree and blocks shell commands targeting the main checkout, **but defaults to branching
  from the repository's default branch rather than the parent session's `HEAD`**. When working on
  a feature branch, confirm the base branch/revision before relying on worktree diffs.
- **Tool restrictions vs. hooks:** `tools` and `disallowedTools` filter whole tools (`disallowedTools`
  with a command specifier like `Bash(git push *)` removes the entire `Bash` tool). For
  fine-grained command filtering inside a subagent, use a `PreToolUse` hook or session permission
  rules — and remember that in Claude Code `permissions.deny` always outranks `allow`.
- **Background default and permissions:** background subagents run with a slightly reduced
  built-in tool set and surface permission prompts in the main session; session-wide approvals
  answered from a child prompt apply to the whole session.
- **Subagents vs. Agent Teams:** single-session subagents report only back to the launcher. Use
  Agent Teams only when separate sessions truly need peer-to-peer messaging and a shared
  self-claiming task list (higher token and coordination overhead).

## OpenAI Codex

Primary docs: <https://developers.openai.com/codex/agent-configuration/subagents.md>

Key operational rules when launching subagents in Codex:

- **Enabled by default:** current Codex releases enable subagent workflows by default across
  app, CLI, and IDE (`agents.enabled = true` in `config.toml`; cap concurrency with
  `agents.max_concurrent_threads_per_session`). In CLI, use `/subagents` to inspect or switch
  between active agent threads.
- **Built-in vs. custom agents:** start with `explorer` for read-heavy discovery and `worker` for
  bounded implementation/fixes. Define project-scoped custom agents as standalone TOML files in
  `.codex/agents/<name>.toml` with required `name`, `description`, and `developer_instructions`.
- **Advisory vs. enforced sandbox caveat:** custom agent files inherit the parent turn's
  `sandbox_mode`, `approval_policy`, `model_provider`, and `mcp_servers` — they cannot create a
  separate read-only sandbox by setting `sandbox_mode` in the agent TOML. Use feature toggles
  (such as `features.shell_tool = false`) where supported to narrow tool access, and always treat
  "do not edit files" in `developer_instructions` as advisory by checking `git status`/`git diff`
  in the parent.
- **Model and reasoning effort:** explicit spawn settings, `[agents]` defaults, or custom agent
  `model` / `model_reasoning_effort` fields let you route fast scans to lighter models and deep
  reviews to higher effort without changing the parent session's settings.

## Fallback when no native subagent tool exists

If the active harness does not expose a native subagent tool (or subagents are disabled or hit a
hard concurrency/rate cap):

1. Keep the exact same task decomposition, ownership boundaries, and wave verification gates, but
   execute tasks **sequentially in the parent session** rather than fabricating ad-hoc background
   shell loops.
2. Only launch external agent CLI processes (for example, headless `opencode`, `claude -p`, or
   `codex` invocations, or container-isolated worker fleets) if the user explicitly asks for
   cross-CLI or external-process orchestration and approves the authentication, cost, and sandbox
   boundaries.
